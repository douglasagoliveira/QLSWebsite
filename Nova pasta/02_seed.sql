-- =============================================================================
-- QLS — 02_seed.sql: categorias, produtos e variantes (gerado de LEDYI_Products_Full_Catalog.xlsx)
-- 10 categorias · 50 produtos (status draft) · 202 variantes. Rodar DEPOIS de 01_schema.sql.
-- Idempotente por slug/sku. Substitui os 6 produtos de exemplo anteriores.
-- =============================================================================

insert into public.categories (name, slug, description, position, seo_title, seo_description, seo_keywords) values
  ('LED Neon Flex', 'led-neon-flex', 'Silicone and PU LED neon flex for architectural, hospitality and outdoor lighting, in AC and DC versions.', 1, 'LED Neon Flex | Luxury Lighting | QLS', 'Explore QLS LED neon flex: side-bend, top-bend, 360° and 3D profiles, IP65–IP68. Build your list and request a tailored quote.', array['led neon flex','silicone led neon','neon flex sydney'])
on conflict (slug) do nothing;

insert into public.categories (parent_id, name, slug, position, seo_title, seo_description, seo_keywords)
select (select id from public.categories where slug = 'led-neon-flex'), v.name, v.slug, v.position, v.seo_title, v.seo_description, v.seo_keywords from (values
  ('AC Neon', 'ac-neon', 1, 'AC Neon LED Flex | QLS', 'Explore 4 AC Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['ac neon','led neon flex']),
  ('Black Neon', 'black-neon', 2, 'Black Neon LED Flex | QLS', 'Explore 4 Black Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['black neon','led neon flex']),
  ('Corner Neon', 'corner-neon', 3, 'Corner Neon LED Flex | QLS', 'Explore 1 Corner Neon LED flex model. Build your list and request a tailored quote from QLS in Sydney.', array['corner neon','led neon flex']),
  ('Sauna Neon', 'sauna-neon', 4, 'Sauna Neon LED Flex | QLS', 'Explore 3 Sauna Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['sauna neon','led neon flex']),
  ('Standard Neon', 'standard-neon', 5, 'Standard Neon LED Flex | QLS', 'Explore 29 Standard Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['standard neon','led neon flex']),
  ('Long Run Neon', 'long-run-neon', 6, 'Long Run Neon LED Flex | QLS', 'Explore 2 Long Run Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['long run neon','led neon flex']),
  ('Full Spectrum Neon', 'full-spectrum-neon', 7, 'Full Spectrum Neon LED Flex | QLS', 'Explore 1 Full Spectrum Neon LED flex model. Build your list and request a tailored quote from QLS in Sydney.', array['full spectrum neon','led neon flex']),
  ('PU IP68 Neon', 'pu-ip68-neon', 8, 'PU IP68 Neon LED Flex | QLS', 'Explore 4 PU IP68 Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['pu ip68 neon','led neon flex']),
  ('UL676 IP68 Neon', 'ul676-ip68-neon', 9, 'UL676 IP68 Neon LED Flex | QLS', 'Explore 2 UL676 IP68 Neon LED flex models. Build your list and request a tailored quote from QLS in Sydney.', array['ul676 ip68 neon','led neon flex'])
) as v(name, slug, position, seo_title, seo_description, seo_keywords)
on conflict (slug) do nothing;

-- NA-S1220
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NA-S1220', 'na-s1220', 'NA-S1220 LED Neon Flex', 'AC Neon · Side Bend · IP67', 'QLS', 'draft', 'simple', false, 1, 'Mains-voltage side-bend IP67 silicone LED neon flex in a 12 mm by 20 mm profile, running straight from AC 230 V with up to 30 m from one feed.', 'NA-S1220 is a side-bend silicone LED neon flex profile that runs directly from AC 230 V mains with no driver, in a 12 mm by 20 mm cross section at 12 W/m, with single-color white from 1800 K to 6500 K at CRI ≥90, a 100 mm cutting unit and runs of up to 30 m from one end. The strip bends horizontally in the mounting plane while the emitting face keeps facing the viewer. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength with IP67 resistance to salt solution, acids, alkalis, corrosive gases, fire and UV. Rated working life ≥50,000 hours.', array['IP67','AC 230 V','Side bend','5-year warranty'], array['AC Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 20, 'NA-S1220 LED Neon Flex IP67 AC 230 V | QLS', 'Mains-voltage side-bend IP67 silicone LED neon flex in a 12 mm by 20 mm profile, running straight from AC 230 V with up to 30 m from one feed.', array['ac neon','silicone LED neon flex','IP67','AC 230 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'na-s1220 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 349, 12, 'AC 230 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. Runs directly from Australian 230 V mains with no driver. Australian plug/tail (AS/NZS 3112) and RCM marking are mandatory; installation must follow AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12 mm x 20 mm", "power_options": "12 W/m", "color_temperatures": "1800K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "30 m", "min_operating_temp": "-25 °C", "config_code": "NA-S1220AC230-Cx-B", "photometric": "1800K (+100/−100 K) · CRI ≥90 · 349 lm/m · 29.1 lm/W · 100 mm · 30 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ac-neon'), true from p
)
select 1 from p;

-- NA-T1607
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NA-T1607', 'na-t1607', 'NA-T1607 LED Neon Flex', 'AC Neon · Top Bend · IP65', 'QLS', 'draft', 'simple', false, 2, 'Mains-voltage top-bend IP65 silicone LED neon flex in a slim 16 mm by 7 mm cross section, running straight from AC 230 V with up to 50 m from one feed.', 'NA-T1607 is a slim top-bend silicone LED neon flex profile that runs directly from AC 230 V mains with no driver, in a 16 mm by 7 mm cross section at 12 W/m, with single-color white from 1800 K to 6500 K at CRI ≥90, a 100 mm cutting unit and runs of up to 50 m from one end. An AC 120 V version is also published on the specification sheet, with runs of up to 30 m from one end. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength with IP65 resistance to salt solution, acids, alkalis, corrosive gases, fire and UV. Rated working life ≥50,000 hours.', array['IP65','AC 230 V','Top bend','5-year warranty'], array['AC Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 7, 'NA-T1607 LED Neon Flex IP65 AC 230 V | QLS', 'Mains-voltage top-bend IP65 silicone LED neon flex in a slim 16 mm by 7 mm cross section, running straight from AC 230 V with up to 50 m from one feed.', array['ac neon','silicone LED neon flex','IP65','AC 230 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'na-t1607 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 575, 12, 'AC 230 V', 'IP65', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP65 is for dry, internal areas only — it is NOT compliant for Australian bathrooms, kitchens or outdoor locations under AS/NZS 60598.1. Runs directly from Australian 230 V mains with no driver. Australian plug/tail (AS/NZS 3112) and RCM marking are mandatory; installation must follow AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 7 mm", "power_options": "12 W/m", "color_temperatures": "1800K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "50 m", "min_operating_temp": "-25 °C", "config_code": "NA-T1607AC230-Cx-A", "photometric": "1800K (+100/−100 K) · CRI ≥90 · 575 lm/m · 47.9 lm/W · 100 mm · 50 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ac-neon'), true from p
)
select 1 from p;

-- NA-T1615-AC12V
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NA-T1615-AC12V', 'na-t1615-ac12v', 'NA-T1615-AC12V LED Neon Flex', 'AC Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 3, 'Top-bend IP67 silicone LED neon flex for AC 12 V supplies: the NA-T1615 16 mm by 15 mm profile at 10 W/m, single-color white from 2700 K to 6500 K, up to 5 m from one feed.', 'NA-T1615-AC12V is the AC 12 V version of the NA-T1615 top-bend silicone LED neon flex: the same 16 mm by 15 mm profile, powered from an isolated AC 12 V constant-voltage supply (ripple below 5 %) at 10 W/m, with single-color white from 2700 K to 6500 K at CRI ≥90, a 35.7 mm cutting unit and runs of up to 5 m from one end with the standard 30 cm cable. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength with IP67 resistance to salt solution, acids, alkalis and UV, IK10 impact rating and anti-yellowing. It bends vertically down to a 200 mm diameter, is dimmable with a dimmer matched to the rated voltage, and has an LED life of 50,000 hours or more.', array['IP67','AC 12 V','Top bend','5-year warranty'], array['AC Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NA-T1615-AC12V LED Neon Flex IP67 AC 12 V | QLS', 'Top-bend IP67 silicone LED neon flex for AC 12 V supplies: the NA-T1615 16 mm by 15 mm profile at 10 W/m, single-color white from 2700 K to 6500 K, up to 5…', array['ac neon','silicone LED neon flex','IP67','AC 12 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'na-t1615-ac12v led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, material, finish, lifespan_hours, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 504, 10, 'AC 12 V', 'IP67', true, 'Silicone', 'Milky White', 50000, 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. Mains-voltage variant — verify the input voltage against Australian 230 V supply and confirm RCM marking before sale. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "10 W/m", "color_temperatures": "2700K, 3000K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "config_code": "NA-T1615AC12-Cx-A", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 504 lm/m · 50.4 lm/W · 35.7 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ac-neon'), true from p
)
select 1 from p;

-- NA-T1615
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NA-T1615', 'na-t1615', 'NA-T1615 LED Neon Flex', 'AC Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 4, 'Mains-voltage top-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section, running straight from AC 230 V with up to 30 m from one feed.', 'NA-T1615 is a top-bend silicone LED neon flex profile that runs directly from AC 230 V mains with no driver, in a 16 mm by 15 mm cross section at 12 W/m, with single-color white from 1800 K to 6500 K at CRI ≥90, a 100 mm cutting unit and runs of up to 30 m from one end. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength with IP67 resistance to salt solution, acids, alkalis, corrosive gases, fire and UV. Rated working life ≥50,000 hours.', array['IP67','AC 230 V','Top bend','5-year warranty'], array['AC Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NA-T1615 LED Neon Flex IP67 AC 230 V | QLS', 'Mains-voltage top-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section, running straight from AC 230 V with up to 30 m from one feed.', array['ac neon','silicone LED neon flex','IP67','AC 230 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'na-t1615 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 476, 12, 'AC 230 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. Runs directly from Australian 230 V mains with no driver. Australian plug/tail (AS/NZS 3112) and RCM marking are mandatory; installation must follow AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "12 W/m", "color_temperatures": "1800K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "30 m", "min_operating_temp": "-25 °C", "config_code": "NA-T1615AC230-Cx-K", "photometric": "1800K (+100/−100 K) · CRI ≥90 · 476 lm/m · 39.7 lm/W · 100 mm · 30 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ac-neon'), true from p
)
select 1 from p;

-- NB-R25
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NB-R25', 'nb-r25', 'NB-R25 LED Neon Flex', 'Black Neon · 360° · IP65', 'QLS', 'draft', 'variable', false, 5, 'Black-body 360° round IP65 silicone LED neon flex with a 25 mm diameter.', 'NB-R25 is a round silicone LED neon flex profile with a black silicone body and a 25 mm diameter that emits through 360° with no shadow, for DC 24 V input in published single-color, tunable-white, RGB and RGBW configurations at 5 W or 10 W per metre. Switched off, the black body reads as a dark line and blends into dark facades, joinery and signage. The integrated-extrusion silicone housing is rated IP65 with resistance to salt, acids, alkalis, UV and fire.', array['IP65','DC 24 V','360° bend','5-year warranty'], array['Black Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 25, 25, 'NB-R25 LED Neon Flex IP65 DC 24 V | QLS', 'Black-body 360° round IP65 silicone LED neon flex with a 25 mm diameter.', array['black neon','silicone LED neon flex','IP65','DC 24 V','360° bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nb-r25 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2200, 6500, 90, 'DC 24 V', 'IP65', 'Silicone', 'Black', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP65 is for dry, internal areas only — it is NOT compliant for Australian bathrooms, kitchens or outdoor locations under AS/NZS 60598.1. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "360°", "housing_color": "Black", "cross_section": "25 mm x 25 mm", "power_options": "5–16 W/m", "color_temperatures": "2200K, 2400K, 2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'black-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NB-R25V24-Cx-5W', '{"config_code": "NB-R25V24-Cx", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2400K–5000K, 5 fixed colors", "photometric": "2400K (+100/−100 K) · — · CRI ≥90 · 37 lm/m · 7.4 lm/W · 5 m"}'::jsonb, 1),
    ('NB-R25V24-Cx-10W', '{"config_code": "NB-R25V24-Cx", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2400K–5000K, 5 fixed colors", "photometric": "2400K (+100/−100 K) · — · CRI ≥90 · 70 lm/m · 7 lm/W · 5 m"}'::jsonb, 2),
    ('NB-R25V24-Ca-5W', '{"config_code": "NB-R25V24-Ca", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 2.5 W/m · 16 lm/m · 6.5 lm/W · 5 m"}'::jsonb, 3),
    ('NB-R25V24-Ca-10W', '{"config_code": "NB-R25V24-Ca", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 33 lm/m · 6.4 lm/W · 5 m"}'::jsonb, 4),
    ('NB-R25V24-Crgb-5W', '{"config_code": "NB-R25V24-Crgb", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 1.6 W/m · 2.7 lm/m · 1.7 lm/W · 5 m"}'::jsonb, 5),
    ('NB-R25V24-Crgb-10W', '{"config_code": "NB-R25V24-Crgb", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 4.6 lm/m · 1.4 lm/W · 5 m"}'::jsonb, 6),
    ('NB-R25V24-Crgbwx-16W', '{"config_code": "NB-R25V24-Crgbwx", "voltage": "DC 24 V", "power": "16 W/m", "driver": "CV", "spec": "White 2200K–4500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 4 W/m · 2 lm/m · 0.6 lm/W · 5 m"}'::jsonb, 7)
) as v(sku, options, position);

-- NB-S1220
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NB-S1220', 'nb-s1220', 'NB-S1220 LED Neon Flex', 'Black Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 6, 'Black-body side-bend IP67 silicone LED neon flex in a 12 mm by 20 mm profile.', 'NB-S1220 is a side-bend silicone LED neon flex profile with a black silicone body, a 12 mm by 20 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB and RGBW configurations. The strip bends horizontally in the mounting plane while the emitting face keeps facing the viewer; switched off, the black body reads as a dark line and blends into dark facades, joinery and signage. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high strength with IP67 resistance to salt solution, acids, alkalis and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Black Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 20, 'NB-S1220 LED Neon Flex IP67 DC 24 V | QLS', 'Black-body side-bend IP67 silicone LED neon flex in a 12 mm by 20 mm profile.', array['black neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nb-s1220 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Black', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Black", "cross_section": "12 mm x 20 mm", "power_options": "10–15 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–18 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'black-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NB-S1220V24-CCx-E-10W', '{"config_code": "NB-S1220V24-CCx-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2700K–6500K, 6 fixed colors", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 103 lm/m · 10.3 lm/W · 50 mm · 17 m"}'::jsonb, 1),
    ('NB-S1220V24-Ca-E-10W', '{"config_code": "NB-S1220V24-Ca-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 55 lm/m · 11 lm/W · 62.5 mm · 5 m"}'::jsonb, 2),
    ('NB-S1220V24-Crgb-E-10W', '{"config_code": "NB-S1220V24-Crgb-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 11 lm/m · 3.4 lm/W · 83.3 mm · 5 m"}'::jsonb, 3),
    ('NB-S1220V24-Crgbwx-E-15W', '{"config_code": "NB-S1220V24-Crgbwx-E", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.3 W/m · 12 lm/m · 3.5 lm/W · 83.3 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NB-T1010
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NB-T1010', 'nb-t1010', 'NB-T1010 LED Neon Flex', 'Black Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 7, 'Black-body top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', 'NB-T1010 is a top-bend silicone LED neon flex profile with a black silicone body, a 10 mm by 10 mm cross section, DC 24 V input, and a published single-color configuration in white from 2700 K to 6500 K plus six fixed colors. Switched off, the black body reads as a dark line and blends into dark facades, joinery and signage; switched on, its optical distribution structure gives a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high strength with IP67 resistance to salt solution, acids, alkalis and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Black Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NB-T1010 LED Neon Flex IP67 DC 24 V | QLS', 'Black-body top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', array['black neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nb-t1010 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 170, 10, 'DC 24 V', 'IP67', 'Silicone', 'Black', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Black", "cross_section": "10 mm x 10 mm", "power_options": "10 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "100 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink", "config_code": "NB-T1010V24-Cx-H", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 170 lm/m · 17 lm/W · 35.7 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'black-neon'), true from p
)
select 1 from p;

-- NB-T1615
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NB-T1615', 'nb-t1615', 'NB-T1615 LED Neon Flex', 'Black Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 8, 'Black-body top-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section.', 'NB-T1615 is a top-bend silicone LED neon flex profile with a black silicone body, a 16 mm by 15 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB and RGBW configurations. Switched off, the black body reads as a dark line and blends into dark facades, joinery and signage; switched on, its optical distribution structure gives a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high strength with IP67 resistance to salt solution, acids, alkalis and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Black Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NB-T1615 LED Neon Flex IP67 DC 24 V | QLS', 'Black-body top-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section.', array['black neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nb-t1615 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Black', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Black", "cross_section": "16 mm x 15 mm", "power_options": "10–15 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–18 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'black-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NB-T1615V24-CCx-E-10W', '{"config_code": "NB-T1615V24-CCx-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2700K–6500K, 6 fixed colors", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 152 lm/m · 15.2 lm/W · 50 mm · 17 m"}'::jsonb, 1),
    ('NB-T1615V24-Ca-E-10W', '{"config_code": "NB-T1615V24-Ca-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 74 lm/m · 14.8 lm/W · 62.5 mm · 5 m"}'::jsonb, 2),
    ('NB-T1615V24-Crgb-E-10W', '{"config_code": "NB-T1615V24-Crgb-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 17 lm/m · 5.1 lm/W · 83.3 mm · 5 m"}'::jsonb, 3),
    ('NB-T1615V24-Crgbwx-E-15W', '{"config_code": "NB-T1615V24-Crgbwx-E", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.3 W/m · 19 lm/m · 5.8 lm/W · 83.3 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NC-T2210
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NC-T2210', 'nc-t2210', 'NC-T2210 LED Neon Flex', 'Corner Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 9, 'Corner-mount top-bend IP67 silicone LED neon flex that sits in a 90° angle, DC 24 V, 5 or 10 W/m.', 'NC-T2210 is a top-bend silicone LED neon flex profile designed for corners: its 21.9 mm by 10.2 mm cross section sits in a 90° right angle and outlines ceilings, coves and joinery with one continuous line. DC 24 V input with single-color white from 1800 K to 6500 K at CRI ≥90, at 5 or 10 W/m, a 25 mm cutting unit and runs of up to 8 m from one end. The co-extruded high-transmittance silicone body and optical distribution structure give a uniform illuminated surface without shadows, with IP67 protection and excellent toughness. LED working life ≥50,000 hours.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Corner Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 21.9, 10.2, 'NC-T2210 LED Neon Flex IP67 DC 24 V | QLS', 'Corner-mount top-bend IP67 silicone LED neon flex that sits in a 90° angle, DC 24 V, 5 or 10 W/m.', array['corner neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nc-t2210 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "21.9 mm x 10.2 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–8 m (configuration-specific)", "min_operating_temp": "-25 °C"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'corner-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NC-T2210V24-Cx-A-5W', '{"config_code": "NC-T2210V24-Cx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K", "photometric": "1800K (+150/−150 K) · CRI ≥90 · 294 lm/m · 58.8 lm/W · 25 mm · 8 m"}'::jsonb, 1),
    ('NC-T2210V24-Cx-A-10W', '{"config_code": "NC-T2210V24-Cx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K", "photometric": "1800K (+150/−150 K) · CRI ≥90 · 578 lm/m · 57.8 lm/W · 25 mm · 5 m"}'::jsonb, 2)
) as v(sku, options, position);

-- NHT-S1617
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NHT-S1617', 'nht-s1617', 'NHT-S1617 LED Neon Flex', 'Sauna Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 10, 'Sauna-rated side-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, for ambient temperatures up to 105 °C.', 'NHT-S1617 is a side-bend silicone LED neon flex profile designed for sauna and steam-room environments, with a 16 mm by 17 mm cross section, DC 24 V input, and published single-color, tunable-white and RGBW configurations. The strip bends horizontally in the mounting plane while the emitting face keeps facing the viewer. Its co-extruded Dow Corning silicone body resists heat and humidity and keeps working at ambient temperatures from -25 °C up to 105 °C, and the IP67 seal keeps steam and moisture out so the strip continues to light the room. Lumileds LEDs hold stable output at high temperature; the tunable-white and RGBW versions work with smart control systems for remote and automatic scene changes. Three-year warranty.', array['IP67','DC 24 V','Side bend','3-year warranty'], array['Sauna Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NHT-S1617 LED Neon Flex IP67 DC 24 V | QLS', 'Sauna-rated side-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, for ambient temperatures up to 105 °C.', array['sauna neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nht-s1617 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Rated for ambient temperatures up to 105 °C, meeting Australian sauna and steam-room requirements; hard-wired installation per AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "5–10 W/m", "color_temperatures": "2700K, 3000K, 3200K, 3500K, 4000K, 4500K, 5000K, 5700K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'sauna-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NHT-S1617V24-Cx-B-5W', '{"config_code": "NHT-S1617V24-Cx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2700K–6500K"}'::jsonb, 1),
    ('NHT-S1617V24-Ca-B-5W', '{"config_code": "NHT-S1617V24-Ca-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 386 lm/m · 77.2 lm/W · 71.4 mm · 5 m"}'::jsonb, 2),
    ('NHT-S1617V24-Crgbwx-B-10W', '{"config_code": "NHT-S1617V24-Crgbwx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–5700K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 2.5 W/m · 73 lm/m · 29 lm/W · 83.3 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NHT-T1010
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NHT-T1010', 'nht-t1010', 'NHT-T1010 LED Neon Flex', 'Sauna Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 11, 'Sauna-rated top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section, for ambient temperatures up to 105 °C.', 'NHT-T1010 is a top-bend silicone LED neon flex profile designed for sauna and steam-room environments, with a 10 mm by 10 mm cross section, DC 24 V input, 5 W/m, and a single-color white range from 2700 K to 6500 K at CRI ≥90. Its co-extruded Dow Corning silicone body resists heat and humidity and keeps working at ambient temperatures from -25 °C up to 105 °C, and the IP67 seal keeps steam and moisture out so the strip continues to light the room. Lumileds LEDs hold stable output at high temperature, the low-voltage supply keeps the installation safe, and the strip is dimmable with phase-cut, 0/1–10 V and PWM drivers. Three-year warranty.', array['IP67','DC 24 V','Top bend','3-year warranty'], array['Sauna Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NHT-T1010 LED Neon Flex IP67 DC 24 V | QLS', 'Sauna-rated top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section, for ambient temperatures up to 105 °C.', array['sauna neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nht-t1010 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 428, 5, 'DC 24 V', 'IP67', true, array['Phase-cut','0/1–10V','PWM'], 'Silicone', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Rated for ambient temperatures up to 105 °C, meeting Australian sauna and steam-room requirements; hard-wired installation per AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "5 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "config_code": "NHT-T1010V24-Cx-C", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 428 lm/m · 85.6 lm/W · 50 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'sauna-neon'), true from p
)
select 1 from p;

-- NHT-T1617
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NHT-T1617', 'nht-t1617', 'NHT-T1617 LED Neon Flex', 'Sauna Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 12, 'Sauna-rated top-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, for ambient temperatures up to 105 °C.', 'NHT-T1617 is a top-bend silicone LED neon flex profile designed for sauna and steam-room environments, with a 16 mm by 17 mm cross section, DC 24 V input, and published single-color, tunable-white and RGBW configurations. Its co-extruded Dow Corning silicone body resists heat and humidity and keeps working at ambient temperatures from -25 °C up to 105 °C, and the IP67 seal keeps steam and moisture out so the strip continues to light the room. Lumileds LEDs hold stable output at high temperature; the tunable-white and RGBW versions work with smart control systems for remote and automatic scene changes, helping create a calm, relaxing atmosphere. Three-year warranty.', array['IP67','DC 24 V','Top bend','3-year warranty'], array['Sauna Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NHT-T1617 LED Neon Flex IP67 DC 24 V | QLS', 'Sauna-rated top-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, for ambient temperatures up to 105 °C.', array['sauna neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nht-t1617 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Rated for ambient temperatures up to 105 °C, meeting Australian sauna and steam-room requirements; hard-wired installation per AS/NZS 3000. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "5–10 W/m", "color_temperatures": "2700K, 3000K, 3200K, 3500K, 3700K, 4000K, 4500K, 5000K, 5700K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'sauna-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NHT-T1617V24-Cx-A-5W', '{"config_code": "NHT-T1617V24-Cx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2700K–6500K"}'::jsonb, 1),
    ('NHT-T1617V24-Ca-A-5W', '{"config_code": "NHT-T1617V24-Ca-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 414 lm/m · 82.7 lm/W · 71.4 mm · 5 m"}'::jsonb, 2),
    ('NHT-T1617V24-Crgbwx-A-10W', '{"config_code": "NHT-T1617V24-Crgbwx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–5700K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 2.5 W/m · 88 lm/m · 35 lm/W · 83.3 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NS-3D0808
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-3D0808', 'ns-3d0808', 'NS-3D0808 LED Neon Flex', 'Standard Neon · 3D Bend · IP67', 'QLS', 'draft', 'simple', false, 13, '3D-bend IP67 silicone LED neon flex in an 8 mm by 8 mm cross section that bends both vertically and horizontally.', 'NS-3D0808 is a 3D-bend silicone LED neon flex profile with an 8 mm by 8 mm cross section, DC 24 V input, 6 W/m, and a published single-color configuration in white from 1800 K to 6500 K at CRI ≥90 plus five fixed colors. The strip bends both vertically and horizontally (minimum bending diameter 100 mm as a top bend and 350 mm as a side bend), so one small profile follows curves in both planes, indoors and outdoors. Its co-extruded silicone body gives premium UV resistance, chemical stability and abrasion resistance with IP67 protection; 25 mm cutting increments allow precise field lengths, the light is uniform and dimmable, and a dust-free matt finish is optional.', array['IP67','DC 24 V','3d bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 8, 8, 'NS-3D0808 LED Neon Flex IP67 DC 24 V | QLS', '3D-bend IP67 silicone LED neon flex in an 8 mm by 8 mm cross section that bends both vertically and horizontally.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','3d bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-3d0808 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 208, 6, 'DC 24 V', 'IP67', true, 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "3D Bend", "housing_color": "Milky White", "cross_section": "8 mm x 8 mm", "power_options": "6 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "350 mm", "max_run_length": "7 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange", "config_code": "NS-3D0808V24-Cx-A", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 208 lm/m · 34.6 lm/W · 25 mm · 7 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-3D1010
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-3D1010', 'ns-3d1010', 'NS-3D1010 LED Neon Flex', 'Standard Neon · 3D Bend · IP67', 'QLS', 'draft', 'simple', false, 14, '3D-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section that bends both vertically and horizontally.', 'NS-3D1010 is a 3D-bend silicone LED neon flex profile with a 10 mm by 10 mm cross section, DC 24 V input, 10 W/m, and a published single-color configuration in white from 2700 K to 6500 K at CRI ≥90 plus six fixed colors. It combines top bend and side bend in one strip, with a minimum bending diameter of 300 mm in either direction, to follow curves in different planes of a space. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength with IP67 resistance to salt solution, acids, alkalis and UV.', array['IP67','DC 24 V','3d bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NS-3D1010 LED Neon Flex IP67 DC 24 V | QLS', '3D-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section that bends both vertically and horizontally.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','3d bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-3d1010 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 464, 10, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "3D Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "10 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "300 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink", "config_code": "NS-3D1010V24-Cx-F", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 464 lm/m · 46.4 lm/W · 35.7 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-3D1615
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-3D1615', 'ns-3d1615', 'NS-3D1615 LED Neon Flex', 'Standard Neon · 3D Bend · IP67', 'QLS', 'draft', 'variable', false, 15, '3D-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section, in single color, tunable white and RGB.', 'NS-3D1615 is a 3D-bend silicone LED neon flex profile with a 16 mm by 15 mm cross section, DC 24 V input, and published single-color, tunable-white and RGB configurations. The strip bends both vertically and horizontally: the single-color version down to a 200 mm bending diameter, the tunable-white and RGB versions down to 500 mm. Its optical distribution structure gives a uniform illuminated surface without shadows, and the integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength with IP67 resistance to salt solution, acids, alkalis and UV.', array['IP67','DC 24 V','3d bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NS-3D1615 LED Neon Flex IP67 DC 24 V | QLS', '3D-bend IP67 silicone LED neon flex in a 16 mm by 15 mm cross section, in single color, tunable white and RGB.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','3d bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-3d1615 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "3D Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "10 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "500 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-3D1615V24-Cx-C-10W', '{"config_code": "NS-3D1615V24-Cx-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2100K–6500K, 5 fixed colors", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 600 lm/m · 60 lm/W · 50 mm · 5 m"}'::jsonb, 1),
    ('NS-3D1615V24-Ca-C-10W', '{"config_code": "NS-3D1615V24-Ca-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 245 lm/m · 49 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NS-3D1615V24-Crgb-C-10W', '{"config_code": "NS-3D1615V24-Crgb-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 66 lm/m · 20 lm/W · 50 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NS-3D1617
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-3D1617', 'ns-3d1617', 'NS-3D1617 LED Neon Flex', 'Standard Neon · 3D Bend · IP67', 'QLS', 'draft', 'variable', false, 16, '3D-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, in single color, tunable white, RGB and RGBW.', 'NS-3D1617 is a 3D-bend silicone LED neon flex profile with a 16 mm by 17 mm cross section, DC 24 V input, and published single-color (constant-voltage and constant-current), tunable-white, RGB and RGBW configurations. The strip bends both vertically and horizontally down to a 300 mm bending diameter, so one profile adapts to a wide range of installation environments. The high-transmittance silicone body with its optical distribution structure gives uniform surface light without shadows, with no transparent window and no light leakage from the side or bottom, clear laser printing and accurate cutting marks. IP67 protection with resistance to salt, acids, alkalis and UV suits harsh and outdoor environments; the light is dimmable, and an optional matte finish gives a smooth, dust-resistant surface with consistent finished color.', array['IP67','DC 24 V','3d bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-3D1617 LED Neon Flex IP67 DC 24 V | QLS', '3D-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section, in single color, tunable white, RGB and RGBW.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','3d bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-3d1617 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimmable, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', true, 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "3D Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "4.8–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "300 mm", "max_run_length": "5–16 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-3D1617V24-Cx-N-5W', '{"config_code": "NS-3D1617V24-Cx-N", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 293 lm/m · 58.6 lm/W · 50 mm · 8 m"}'::jsonb, 1),
    ('NS-3D1617V24-Cx-N-10W', '{"config_code": "NS-3D1617V24-Cx-N", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 552 lm/m · 55.2 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NS-3D1617V24-CCx-N-4.8W', '{"config_code": "NS-3D1617V24-CCx-N", "voltage": "DC 24 V", "power": "4.8 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 281 lm/m · 58.6 lm/W · 50 mm · 10 m"}'::jsonb, 3),
    ('NS-3D1617V24-CCx-N-9.6W', '{"config_code": "NS-3D1617V24-CCx-N", "voltage": "DC 24 V", "power": "9.6 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 530 lm/m · 55.2 lm/W · 50 mm · 6 m"}'::jsonb, 4),
    ('NS-3D1617V24-Ca-W-10W', '{"config_code": "NS-3D1617V24-Ca-W", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 275 lm/m · 55 lm/W · 62.5 mm · 5 m"}'::jsonb, 5),
    ('NS-3D1617V24-Crgb-W-10W', '{"config_code": "NS-3D1617V24-Crgb-W", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 52 lm/m · 15.8 lm/W · 62.5 mm · 5 m"}'::jsonb, 6),
    ('NS-3D1617V24-Crgbwx-W-15W', '{"config_code": "NS-3D1617V24-Crgbwx-W", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 60 lm/m · 16.1 lm/W · 62.5 mm · 5 m"}'::jsonb, 7)
) as v(sku, options, position);

-- NS-R16
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-R16', 'ns-r16', 'NS-R16 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 17, 'Round-profile top-bend IP67 silicone LED neon flex with a 16 mm by 15.5 mm cross section.', 'NS-R16 is a top-bend silicone LED neon flex profile with a 16 mm by 15.5 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, and SPI configurations. Its optical distribution structure provides a uniform illuminated surface without shadows around the circular profile. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15.5, 'NS-R16 LED Neon Flex IP67 DC 24 V | QLS', 'Round-profile top-bend IP67 silicone LED neon flex with a 16 mm by 15.5 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-r16 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 'DC 24 V', 'IP67', array['SPI'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15.5 mm", "power_options": "10–12.5 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–17 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-R16V24-CCx-A-10W', '{"config_code": "NS-R16V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2100K–6500K, 5 fixed colors", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 560 lm/m · 56 lm/W · 50 mm · 13 m"}'::jsonb, 1),
    ('NS-R16V24-Ca-A-10W', '{"config_code": "NS-R16V24-Ca-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 365 lm/m · 73 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NS-R16V24-Crgb-A-10W', '{"config_code": "NS-R16V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 75 lm/m · 23 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-R16V24-Crgb-WS2811-10P-A-12.5W', '{"config_code": "NS-R16V24-Crgb-WS2811-10P-A", "voltage": "DC 24 V", "power": "12.5 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "control": "SPI", "photometric": "Single channel · Red · 4.8 W/m · 69 lm/m · 14.4 lm/W · 100 mm · 5 m · 10 px/m · WS2811"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-S0306
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S0306', 'ns-s0306', 'NS-S0306 LED Neon Flex', 'Standard Neon · Side Bend · IP65', 'QLS', 'draft', 'simple', false, 18, 'Ultra-slim 3.3 mm side-bend IP65 silicone neon flex with a 25 mm cutting unit.', 'NS-S0306 is a side-bend silicone LED neon flex profile with a 3.3 mm by 6 mm cross section, DC 24 V input, and published single-color configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform illuminated surface without shadows and resists salt solution, acids, alkalis, and UV.', array['IP65','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 3.3, 6, 'NS-S0306 LED Neon Flex IP65 DC 24 V | QLS', 'Ultra-slim 3.3 mm side-bend IP65 silicone neon flex with a 25 mm cutting unit.', array['standard neon','silicone LED neon flex','IP65','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s0306 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6000, 90, 168, 6, 'DC 24 V', 'IP65', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP65 is for dry, internal areas only — it is NOT compliant for Australian bathrooms, kitchens or outdoor locations under AS/NZS 60598.1. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "3.3 mm x 6 mm", "power_options": "6 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6000K", "min_bend_diameter": "30 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange", "config_code": "NS-S0306V24-Cx-A", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 168 lm/m · 28 lm/W · 25 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-S0408
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S0408', 'ns-s0408', 'NS-S0408 LED Neon Flex', 'Standard Neon · Side Bend · IP65', 'QLS', 'draft', 'simple', false, 19, 'Ultra-slim 4 mm side-bend IP65 silicone neon flex with a uniform, shadow-free illuminated surface.', 'NS-S0408 is a side-bend silicone LED neon flex profile with a 4 mm by 8 mm cross section, DC 24 V input, and published single-color configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform illuminated surface without shadows, with IP65 resistance to salt solution, acids, alkalis, and UV.', array['IP65','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 4, 8, 'NS-S0408 LED Neon Flex IP65 DC 24 V | QLS', 'Ultra-slim 4 mm side-bend IP65 silicone neon flex with a uniform, shadow-free illuminated surface.', array['standard neon','silicone LED neon flex','IP65','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s0408 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6000, 90, 172, 6, 'DC 24 V', 'IP65', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP65 is for dry, internal areas only — it is NOT compliant for Australian bathrooms, kitchens or outdoor locations under AS/NZS 60598.1. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "4 mm x 8 mm", "power_options": "6 W/m", "color_temperatures": "1800K, 2100K, 2500K, 2700K, 3000K, 4000K, 5000K, 6000K", "min_bend_diameter": "30 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink", "config_code": "NS-S0408V24-Cx-A", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 172 lm/m · 28.8 lm/W · 50 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-S0612
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S0612', 'ns-s0612', 'NS-S0612 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 20, 'Slim 6 mm side-bend IP67 silicone neon flex with a 50 mm minimum bending diameter.', 'NS-S0612 is a side-bend silicone LED neon flex profile with a 6 mm by 12 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform illuminated surface without shadows and resists salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 6, 12, 'NS-S0612 LED Neon Flex IP67 DC 24 V | QLS', 'Slim 6 mm side-bend IP67 silicone neon flex with a 50 mm minimum bending diameter.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s0612 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "6 mm x 12 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "50 mm", "max_run_length": "5–25 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S0612V24-CCx-A-5W', '{"config_code": "NS-S0612V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 147 lm/m · 29.4 lm/W · 50 mm · 19 m"}'::jsonb, 1),
    ('NS-S0612V24-CCx-A-10W', '{"config_code": "NS-S0612V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 280 lm/m · 28 lm/W · 50 mm · 13 m"}'::jsonb, 2),
    ('NS-S0612V24-Ca-A-10W', '{"config_code": "NS-S0612V24-Ca-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 156 lm/m · 31.1 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-S0612V24-Crgb-A-10W', '{"config_code": "NS-S0612V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 32 lm/m · 9.8 lm/W · 50 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-S0817
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S0817', 'ns-s0817', 'NS-S0817 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 21, 'Slim 8 mm side-bend IP67 silicone neon flex with a uniform, shadow-free illuminated surface.', 'NS-S0817 is a side-bend silicone LED neon flex profile with an 8 mm by 17 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 8, 17, 'NS-S0817 LED Neon Flex IP67 DC 24 V | QLS', 'Slim 8 mm side-bend IP67 silicone neon flex with a uniform, shadow-free illuminated surface.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s0817 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "8 mm x 17 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6000K, 6500K", "min_bend_diameter": "100 mm", "max_run_length": "5–25 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S0817V24-CCx-A-5W', '{"config_code": "NS-S0817V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 205 lm/m · 40.9 lm/W · 50 mm · 19 m"}'::jsonb, 1),
    ('NS-S0817V24-CCx-A-10W', '{"config_code": "NS-S0817V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 390 lm/m · 39 lm/W · 50 mm · 13 m"}'::jsonb, 2),
    ('NS-S0817V24-Ca-A (SMD2835)-10W', '{"config_code": "NS-S0817V24-Ca-A (SMD2835)", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6000K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 204 lm/m · 40.7 lm/W · 62.5 mm · 5 m"}'::jsonb, 3),
    ('NS-S0817V24-Ca-A (SMD3014)-10W', '{"config_code": "NS-S0817V24-Ca-A (SMD3014)", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6000K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 182 lm/m · 36.4 lm/W · 50 mm · 5 m"}'::jsonb, 4),
    ('NS-S0817V24-Crgb-A (SMD4040)-10W', '{"config_code": "NS-S0817V24-Crgb-A (SMD4040)", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 44 lm/m · 13.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 5),
    ('NS-S0817V24-Crgb-A (SMD2835)-10W', '{"config_code": "NS-S0817V24-Crgb-A (SMD2835)", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 39 lm/m · 11.7 lm/W · 50 mm · 5 m"}'::jsonb, 6)
) as v(sku, options, position);

-- NS-S1010
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1010', 'ns-s1010', 'NS-S1010 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'simple', false, 22, 'Compact 10 mm square side-bend IP67 silicone neon flex with a 35.7 mm cutting unit.', 'NS-S1010 is a side-bend silicone LED neon flex profile with a 10 mm by 10 mm cross section, DC 24 V input, and published single-color configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength. The optical distribution structure provides a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NS-S1010 LED Neon Flex IP67 DC 24 V | QLS', 'Compact 10 mm square side-bend IP67 silicone neon flex with a 35.7 mm cutting unit.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1010 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 530, 10, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "10 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "100 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink", "config_code": "NS-S1010V24-Cx-B", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 530 lm/m · 53 lm/W · 35.7 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-S1018
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1018', 'ns-s1018', 'NS-S1018 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 23, 'Narrow 10 mm side-bend IP67 silicone neon flex with an 18 mm-tall profile and RGB options.', 'NS-S1018 is a side-bend silicone LED neon flex profile with a 10 mm by 18 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength. The optical distribution structure provides a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 18, 'NS-S1018 LED Neon Flex IP67 DC 24 V | QLS', 'Narrow 10 mm side-bend IP67 silicone neon flex with an 18 mm-tall profile and RGB options.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1018 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "10 mm x 18 mm", "power_options": "10 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–18 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1018V24-CCx-A-10W', '{"config_code": "NS-S1018V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2100K–6500K, 5 fixed colors", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 275 lm/m · 27.5 lm/W · 50 mm · 17 m"}'::jsonb, 1),
    ('NS-S1018V24-Ca-A-10W', '{"config_code": "NS-S1018V24-Ca-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 162 lm/m · 32.5 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NS-S1018V24-Crgb-A-10W', '{"config_code": "NS-S1018V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 36 lm/m · 11 lm/W · 62.5 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NS-S1023
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1023', 'ns-s1023', 'NS-S1023 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 24, 'Tall, narrow side-bend IP67 silicone neon flex in a 12.5 mm by 23 mm rounded profile.', 'NS-S1023 is a side-bend silicone LED neon flex profile with a 12.5 mm by 23 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform, shadow-free illuminated surface, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12.5, 23, 'NS-S1023 LED Neon Flex IP67 DC 24 V | QLS', 'Tall, narrow side-bend IP67 silicone neon flex in a 12.5 mm by 23 mm rounded profile.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1023 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12.5 mm x 23 mm", "power_options": "10 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–18 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1023V24-CCx-A-10W', '{"config_code": "NS-S1023V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2100K–6500K, 5 fixed colors", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 310 lm/m · 31 lm/W · 50 mm · 17 m"}'::jsonb, 1),
    ('NS-S1023V24-Ca-A-10W', '{"config_code": "NS-S1023V24-Ca-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 180 lm/m · 36 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NS-S1023V24-Crgb-A-10W', '{"config_code": "NS-S1023V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 33 lm/m · 10 lm/W · 62.5 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NS-S1212
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1212', 'ns-s1212', 'NS-S1212 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 25, 'Compact 12 mm square side-bend IP67 silicone neon flex with tunable-white and RGB configurations.', 'NS-S1212 is a side-bend silicone LED neon flex profile with a 12 mm by 12 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform, shadow-free illuminated surface, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 12, 'NS-S1212 LED Neon Flex IP67 DC 24 V | QLS', 'Compact 12 mm square side-bend IP67 silicone neon flex with tunable-white and RGB configurations.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1212 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12 mm x 12 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–25 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1212V24-CCx-D-5W', '{"config_code": "NS-S1212V24-CCx-D", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 241 lm/m · 48.3 lm/W · 50 mm · 19 m"}'::jsonb, 1),
    ('NS-S1212V24-CCx-D-10W', '{"config_code": "NS-S1212V24-CCx-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 460 lm/m · 46 lm/W · 50 mm · 13 m"}'::jsonb, 2),
    ('NS-S1212V24-Ca-D-10W', '{"config_code": "NS-S1212V24-Ca-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 269 lm/m · 53.7 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-S1212V24-Crgb-D-10W', '{"config_code": "NS-S1212V24-Crgb-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 56 lm/m · 17 lm/W · 50 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-S1220
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1220', 'ns-s1220', 'NS-S1220 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 26, 'Side-bend IP67 silicone neon flex with resistance to corrosive gases and fire in a 12 mm by 20 mm profile.', 'NS-S1220 is a side-bend silicone LED neon flex profile with a 12 mm by 20 mm cross section, DC 24 V input, and published single-color, free-cut, tunable-white, RGB, RGBW, and DMX512 configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, while the optical structure produces a uniform, shadow-free surface. The IP67 housing resists salt solution, acids, alkalis, corrosive gases, fire, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 20, 'NS-S1220 LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend IP67 silicone neon flex with resistance to corrosive gases and fire in a 12 mm by 20 mm profile.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1220 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12 mm x 20 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1220V24-Cx-B-5W', '{"config_code": "NS-S1220V24-Cx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 241 lm/m · 48.2 lm/W · 50 mm · 10 m"}'::jsonb, 1),
    ('NS-S1220V24-Cx-B-10W', '{"config_code": "NS-S1220V24-Cx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 459 lm/m · 45.9 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NS-S1220V24-Cx-B-15W', '{"config_code": "NS-S1220V24-Cx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 657 lm/m · 43.8 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-S1220V24-CCx-B-5W', '{"config_code": "NS-S1220V24-CCx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 206 lm/m · 41.3 lm/W · 50 mm · 27 m"}'::jsonb, 4),
    ('NS-S1220V24-CCx-B-10W', '{"config_code": "NS-S1220V24-CCx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 393 lm/m · 39.3 lm/W · 50 mm · 18 m"}'::jsonb, 5),
    ('NS-S1220V24-CCx-B-15W', '{"config_code": "NS-S1220V24-CCx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 563 lm/m · 37.5 lm/W · 50 mm · 12 m"}'::jsonb, 6),
    ('NS-S1220V24MINI-Cx-B-10W', '{"config_code": "NS-S1220V24MINI-Cx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K", "photometric": "1800K (+150/−150 K) · CRI ≥90 · 464 lm/m · 46.4 lm/W · 8.3 mm · 5 m"}'::jsonb, 7),
    ('NS-S1220V24-Ca-B-11W', '{"config_code": "NS-S1220V24-Ca-B", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 9.5 W/m · 516 lm/m · 54.3 lm/W · 71.4 mm · 5 m"}'::jsonb, 8),
    ('NS-S1220V24-Crgb-B-10W', '{"config_code": "NS-S1220V24-Crgb-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 56 lm/m · 16.9 lm/W · 83.3 mm · 5 m"}'::jsonb, 9),
    ('NS-S1220V24-CCrgb-B-11W', '{"config_code": "NS-S1220V24-CCrgb-B", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CC", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.6 W/m · 50 lm/m · 14 lm/W · 125 mm · 13 m"}'::jsonb, 10),
    ('NS-S1220V24-Crgbwx-UCS512C1L-8P-B-15W', '{"config_code": "NS-S1220V24-Crgbwx-UCS512C1L-8P-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 37 lm/m · 7.4 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 11),
    ('NS-S1220V24-Crgbwx-B-15W', '{"config_code": "NS-S1220V24-Crgbwx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 65 lm/m · 17 lm/W · 83.3 mm · 5 m"}'::jsonb, 12),
    ('NS-S1220V24-CCrgbwx-B-15W', '{"config_code": "NS-S1220V24-CCrgbwx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 4000K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.6 W/m · 54 lm/m · 15 lm/W · 125 mm · 10 m"}'::jsonb, 13)
) as v(sku, options, position);

-- NS-S1225
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1225', 'ns-s1225', 'NS-S1225 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 27, 'Side-bend IP67 silicone neon flex with a rounded 12 mm by 25 mm profile and DMX512 pixel options.', 'NS-S1225 is a side-bend silicone LED neon flex profile with a 12 mm by 25 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength. The optical distribution structure provides a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 25, 'NS-S1225 LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend IP67 silicone neon flex with a rounded 12 mm by 25 mm profile and DMX512 pixel options.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1225 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12 mm x 25 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1225V24-CCx-A-5W', '{"config_code": "NS-S1225V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 147 lm/m · 29.4 lm/W · 50 mm · 27 m"}'::jsonb, 1),
    ('NS-S1225V24-CCx-A-10W', '{"config_code": "NS-S1225V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 280 lm/m · 28 lm/W · 50 mm · 18 m"}'::jsonb, 2),
    ('NS-S1225V24-CCx-A-15W', '{"config_code": "NS-S1225V24-CCx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 401 lm/m · 26.7 lm/W · 50 mm · 12 m"}'::jsonb, 3),
    ('NS-S1225V24-Ca-A (SMD2835)-15W', '{"config_code": "NS-S1225V24-Ca-A (SMD2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6000K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 265 lm/m · 35.3 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NS-S1225V24-Ca-A (SMD3014)-15W', '{"config_code": "NS-S1225V24-Ca-A (SMD3014)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6000K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 251 lm/m · 33.4 lm/W · 50 mm · 5 m"}'::jsonb, 5),
    ('NS-S1225V24-Crgb-A (SMD4040)-15W', '{"config_code": "NS-S1225V24-Crgb-A (SMD4040)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 62 lm/m · 12.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 6),
    ('NS-S1225V24-Crgb-A (SMD5050)-15W', '{"config_code": "NS-S1225V24-Crgb-A (SMD5050)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 59 lm/m · 11.8 lm/W · 83.3 mm · 5 m"}'::jsonb, 7),
    ('NS-S1225V24-Crgbwx-A (SMD5050RGB+2835)-15W', '{"config_code": "NS-S1225V24-Crgbwx-A (SMD5050RGB+2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 47 lm/m · 12.6 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-S1225V24-Crgbwx-A (SMD5050RGBW 4in1)-15W', '{"config_code": "NS-S1225V24-Crgbwx-A (SMD5050RGBW 4in1)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 42 lm/m · 11.2 lm/W · 62.5 mm · 5 m"}'::jsonb, 9),
    ('NS-S1225V24-Crgb-UCS512C1L-8P-A-12W', '{"config_code": "NS-S1225V24-Crgb-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "12 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "control": "DMX512", "photometric": "Single channel · Red · 5 W/m · 27 lm/m · 5.3 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 10),
    ('NS-S1225V24-Crgbwx-UCS512C1L-8P-A-15W', '{"config_code": "NS-S1225V24-Crgbwx-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 26 lm/m · 5.1 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 11)
) as v(sku, options, position);

-- NS-S1615
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1615', 'ns-s1615', 'NS-S1615 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 28, 'Side-bend IP67 silicone neon flex with a uniform, shadow-free illuminated surface in a 16 mm by 15 mm profile.', 'NS-S1615 is a side-bend silicone LED neon flex profile with a 16 mm by 15 mm cross section, DC 24 V input, and published single-color, free-cut, tunable-white, RGB, and RGBW configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength. The optical distribution structure provides a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NS-S1615 LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend IP67 silicone neon flex with a uniform, shadow-free illuminated surface in a 16 mm by 15 mm profile.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1615 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "10–15 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–18 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1615V24-CCx-D-10W', '{"config_code": "NS-S1615V24-CCx-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2700K–6500K, 6 fixed colors", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 534 lm/m · 53.4 lm/W · 50 mm · 17 m"}'::jsonb, 1),
    ('NS-S1615V24MINI-Cx-D-10W', '{"config_code": "NS-S1615V24MINI-Cx-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 512 lm/m · 51.2 lm/W · 8.3 mm · 5 m"}'::jsonb, 2),
    ('NS-S1615V24-Ca-D (SMD3014)-15W', '{"config_code": "NS-S1615V24-Ca-D (SMD3014)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 398 lm/m · 53.1 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-S1615V24-Ca-D (SMD2835)-15W', '{"config_code": "NS-S1615V24-Ca-D (SMD2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 398 lm/m · 53.1 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NS-S1615V24-Crgb-D-15W', '{"config_code": "NS-S1615V24-Crgb-D", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 92 lm/m · 18.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 5),
    ('NS-S1615V24-Crgbwx-D-15W', '{"config_code": "NS-S1615V24-Crgbwx-D", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 70 lm/m · 18.7 lm/W · 83.3 mm · 5 m"}'::jsonb, 6)
) as v(sku, options, position);

-- NS-S1617
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1617', 'ns-s1617', 'NS-S1617 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 29, 'Side-bend IP67 silicone neon flex with production lengths up to 30 m and small cutting increments.', 'NS-S1617 is a side-bend silicone LED neon flex profile with a 16 mm by 17 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its horizontal-bending construction provides uniform, dimmable light, with production lengths up to 30 m and small cutting increments for configurable lengths. An optional matt treatment provides a smooth, dust-resistant surface and can reduce finished-product color variation to 3 SDCM steps.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-S1617 LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend IP67 silicone neon flex with production lengths up to 30 m and small cutting increments.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1617 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimmable, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', true, array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–32 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S1617V24-Cx-B-5W', '{"config_code": "NS-S1617V24-Cx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 256 lm/m · 51.1 lm/W · 50 mm · 9 m"}'::jsonb, 1),
    ('NS-S1617V24-Cx-B-10W', '{"config_code": "NS-S1617V24-Cx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 486 lm/m · 48.6 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NS-S1617V24-Cx-B-15W', '{"config_code": "NS-S1617V24-Cx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 701 lm/m · 46.7 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-S1617V24-CCx-B-5W', '{"config_code": "NS-S1617V24-CCx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 212 lm/m · 42.4 lm/W · 50 mm · 24 m"}'::jsonb, 4),
    ('NS-S1617V24-CCx-B-10W', '{"config_code": "NS-S1617V24-CCx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 403 lm/m · 40.3 lm/W · 50 mm · 15 m"}'::jsonb, 5),
    ('NS-S1617V24-CCx-B-15W', '{"config_code": "NS-S1617V24-CCx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 575 lm/m · 38.3 lm/W · 50 mm · 12 m"}'::jsonb, 6),
    ('NS-S1617V24-Ca-B-11W', '{"config_code": "NS-S1617V24-Ca-B", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 10 W/m · 660 lm/m · 66 lm/W · 71.4 mm · 5 m"}'::jsonb, 7),
    ('NS-S1617V24-Crgb-B-10W', '{"config_code": "NS-S1617V24-Crgb-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 61 lm/m · 18.6 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-S1617V24-Crgbwx-B-15W', '{"config_code": "NS-S1617V24-Crgbwx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 70 lm/m · 18.7 lm/W · 83.3 mm · 5 m"}'::jsonb, 9),
    ('NS-S1617V24-Crgbwx-UCS512CL-8P-B-15W', '{"config_code": "NS-S1617V24-Crgbwx-UCS512CL-8P-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 60 lm/m · 12 lm/W · 125 mm · 5 m · 8 px/m · UCS512C1L"}'::jsonb, 10)
) as v(sku, options, position);

-- NS-S1617LR
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S1617LR', 'ns-s1617lr', 'NS-S1617LR LED Neon Flex', 'Long Run Neon · Side Bend · IP67', 'QLS', 'draft', 'simple', false, 30, 'Side-bend silicone LED neon flex that runs up to 24 m from one 24 V feed: anti-breakage PCB with a conductive backplane, 10 W/m, IP67.', 'NS-S1617LR is the side-bend model of LONG RUN Neon: a 16 mm by 17 mm silicone LED neon flex that runs up to 24 m from a single 24 V feed at 10 W/m, compared with 15 m for the standard NS-S1617 at the same light output. Fewer feed points mean fewer cables and joints on long outlines, horizontal curves and corridor runs. The reach comes from an anti-breakage PCB with a 2-in-1 construction: a built-in anti-tensile PC line that takes the strain, and a conductive backplane that carries current alongside the circuit. The backplane lowers voltage drop along the run, lets more current through, draws heat away from the LEDs and keeps the strip conducting as a backup path if the PCB ever cracks. Single-color white from 1800 K to 6500 K at CRI ≥90 with single-bin LEDs and 3-step SDCM from 2700 K to 4000 K, constant-current drive, a 50 mm cutting unit, horizontal bending down to a 200 mm diameter and production lengths up to 30 m. The co-extruded IP67 silicone body resists UV, yellowing, solvents, salt water and abrasion, is IK10 rated and is PWM dimmable (constant-current dimmer output below 2 kHz); LED life over 50,000 hours.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Long Run Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-S1617LR LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend silicone LED neon flex that runs up to 24 m from one 24 V feed: anti-breakage PCB with a conductive backplane, 10 W/m, IP67.', array['long run neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s1617lr led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 403, 10, 'DC 24 V', 'IP67', true, array['PWM'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "24 m", "min_operating_temp": "-25 °C", "config_code": "NS-S1617LRV24-CCx-S", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 403 lm/m · 40.3 lm/W · 50 mm · 24 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'long-run-neon'), true from p
)
select 1 from p;

-- NS-S2020
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S2020', 'ns-s2020', 'NS-S2020 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 31, 'Side-bend IP67 silicone neon flex with a large 20 mm square profile and DMX512 pixel options.', 'NS-S2020 is a side-bend silicone LED neon flex profile with a 20 mm by 20 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform, shadow-free illuminated surface, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 20, 20, 'NS-S2020 LED Neon Flex IP67 DC 24 V | QLS', 'Side-bend IP67 silicone neon flex with a large 20 mm square profile and DMX512 pixel options.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s2020 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "20 mm x 20 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S2020V24-CCx-B-5W', '{"config_code": "NS-S2020V24-CCx-B", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 252 lm/m · 50.4 lm/W · 50 mm · 27 m"}'::jsonb, 1),
    ('NS-S2020V24-CCx-B-10W', '{"config_code": "NS-S2020V24-CCx-B", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 480 lm/m · 48 lm/W · 50 mm · 18 m"}'::jsonb, 2),
    ('NS-S2020V24-CCx-B-15W', '{"config_code": "NS-S2020V24-CCx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 687 lm/m · 45.8 lm/W · 50 mm · 12 m"}'::jsonb, 3),
    ('NS-S2020V24-Ca-F (SMD2835)-15W', '{"config_code": "NS-S2020V24-Ca-F (SMD2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 331 lm/m · 44.1 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NS-S2020V24-Ca-F (SMD3014)-15W', '{"config_code": "NS-S2020V24-Ca-F (SMD3014)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 314 lm/m · 41.8 lm/W · 50 mm · 5 m"}'::jsonb, 5),
    ('NS-S2020V24-Crgb-F (SMD4040)-15W', '{"config_code": "NS-S2020V24-Crgb-F (SMD4040)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 76 lm/m · 15.2 lm/W · 62.5 mm · 5 m"}'::jsonb, 6),
    ('NS-S2020V24-Crgb-F (SMD5050)-15W', '{"config_code": "NS-S2020V24-Crgb-F (SMD5050)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 79 lm/m · 15.7 lm/W · 83.3 mm · 5 m"}'::jsonb, 7),
    ('NS-S2020V24-Crgbwx-F (SMD5050RGB+2835)-15W', '{"config_code": "NS-S2020V24-Crgbwx-F (SMD5050RGB+2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 57 lm/m · 15.3 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-S2020V24-Crgbwx-F (SMD5050RGBW 4in1)-15W', '{"config_code": "NS-S2020V24-Crgbwx-F (SMD5050RGBW 4in1)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 53 lm/m · 14.1 lm/W · 62.5 mm · 5 m"}'::jsonb, 9),
    ('NS-S2020V24-Crgb-UCS512C1L-8P-F-12W', '{"config_code": "NS-S2020V24-Crgb-UCS512C1L-8P-F", "voltage": "DC 24 V", "power": "12 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "control": "DMX512", "photometric": "Single channel · Red · 5 W/m · 33 lm/m · 6.5 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 10),
    ('NS-S2020V24-Crgbwx-UCS512C1L-8P-F-15W', '{"config_code": "NS-S2020V24-Crgbwx-UCS512C1L-8P-F", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4500K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 32 lm/m · 6.4 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 11)
) as v(sku, options, position);

-- NS-S3032
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-S3032', 'ns-s3032', 'NS-S3032 LED Neon Flex', 'Standard Neon · Side Bend · IP67', 'QLS', 'draft', 'variable', false, 32, 'Large-format 30 mm side-bend IP67 silicone neon flex with single-color, tunable-white, RGB, and RGBW options.', 'NS-S3032 is a side-bend silicone LED neon flex profile with a 30 mm by 32 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, and RGBW configurations. Its integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength. The optical distribution structure produces a uniform illuminated surface without shadows, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Side bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 30, 32, 'NS-S3032 LED Neon Flex IP67 DC 24 V | QLS', 'Large-format 30 mm side-bend IP67 silicone neon flex with single-color, tunable-white, RGB, and RGBW options.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-s3032 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "30 mm x 32 mm", "power_options": "15 W/m", "color_temperatures": "2700K, 3000K, 4000K, 6500K", "min_bend_diameter": "500 mm", "max_run_length": "5–12 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-S3032V24-CCx-A-15W', '{"config_code": "NS-S3032V24-CCx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 2700K–6500K, 6 fixed colors", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 645 lm/m · 43 lm/W · 50 mm · 12 m"}'::jsonb, 1),
    ('NS-S3032V24-Ca-B-15W', '{"config_code": "NS-S3032V24-Ca-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 314 lm/m · 41.9 lm/W · 62.5 mm · 5 m"}'::jsonb, 2),
    ('NS-S3032V24-Crgb-B-15W', '{"config_code": "NS-S3032V24-Crgb-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 75 lm/m · 14.9 lm/W · 83.3 mm · 5 m"}'::jsonb, 3),
    ('NS-S3032V24-Crgbwx-B-15W', '{"config_code": "NS-S3032V24-Crgbwx-B", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 63 lm/m · 16.7 lm/W · 83.3 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-T0606
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T0606', 'ns-t0606', 'NS-T0606 LED Neon Flex', 'Standard Neon · Top Bend · IP65', 'QLS', 'draft', 'simple', false, 33, 'Compact top-bend IP65 silicone LED neon flex in a 6 mm by 6 mm cross section.', 'NS-T0606 is a top-bend silicone LED neon flex profile with a 6 mm by 6 mm cross section, DC 24 V input, and a published single-color configuration. Its compact 6 mm profile carries IP65 protection, and its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength while resisting salt solution, acids, alkalis, and UV.', array['IP65','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 6, 6, 'NS-T0606 LED Neon Flex IP65 DC 24 V | QLS', 'Compact top-bend IP65 silicone LED neon flex in a 6 mm by 6 mm cross section.', array['standard neon','silicone LED neon flex','IP65','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t0606 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 5700, 90, 288, 6, 'DC 24 V', 'IP65', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP65 is for dry, internal areas only — it is NOT compliant for Australian bathrooms, kitchens or outdoor locations under AS/NZS 60598.1. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "6 mm x 6 mm", "power_options": "6 W/m", "color_temperatures": "1800K, 2400K, 2700K, 3000K, 3500K, 4000K, 5700K", "min_bend_diameter": "50 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange", "config_code": "NS-T0606V24-Cx-A", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 288 lm/m · 48 lm/W · 25 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-T1010
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1010', 'ns-t1010', 'NS-T1010 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 34, 'Three-sided top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', 'NS-T1010 is a three-sided-light top-bend silicone LED neon flex profile with a 10 mm by 10 mm cross section, DC 24 V input, and a published single-color configuration. Its optical distribution structure provides a uniform illuminated surface without shadows across the three-sided form. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NS-T1010 LED Neon Flex IP67 DC 24 V | QLS', 'Three-sided top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1010 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 645, 10, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "10 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "100 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink", "config_code": "NS-T1010V24-Cx-A", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 645 lm/m · 64.5 lm/W · 35.7 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
select 1 from p;

-- NS-T1010S
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1010S', 'ns-t1010s', 'NS-T1010S LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 35, 'Top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', 'NS-T1010S is a top-bend silicone LED neon flex profile with a 10 mm by 10 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NS-T1010S LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 10 mm by 10 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1010s led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–25 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T1010SV24-CCx-C-5W', '{"config_code": "NS-T1010SV24-CCx-C", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 304 lm/m · 60.9 lm/W · 50 mm · 19 m"}'::jsonb, 1),
    ('NS-T1010SV24-CCx-C-10W', '{"config_code": "NS-T1010SV24-CCx-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 580 lm/m · 58 lm/W · 50 mm · 13 m"}'::jsonb, 2),
    ('NS-T1010SV24-Ca-C-10W', '{"config_code": "NS-T1010SV24-Ca-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 330 lm/m · 65.9 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-T1010SV24-Crgb-C-10W', '{"config_code": "NS-T1010SV24-Crgb-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 69 lm/m · 20.8 lm/W · 50 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-T1212
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1212', 'ns-t1212', 'NS-T1212 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 36, 'Top-bend IP67 silicone LED neon flex in a 12 mm by 12 mm cross section.', 'NS-T1212 is a top-bend silicone LED neon flex profile with a 12 mm by 12 mm cross section, DC 24 V input, and published single-color, tunable-white, and RGB configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 12, 'NS-T1212 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 12 mm by 12 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1212 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "12 mm x 12 mm", "power_options": "5–10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–25 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T1212V24-CCx-A-5W', '{"config_code": "NS-T1212V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 265 lm/m · 53 lm/W · 50 mm · 19 m"}'::jsonb, 1),
    ('NS-T1212V24-CCx-A-10W', '{"config_code": "NS-T1212V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 505 lm/m · 50.5 lm/W · 50 mm · 13 m"}'::jsonb, 2),
    ('NS-T1212V24-Ca-A-10W', '{"config_code": "NS-T1212V24-Ca-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 286 lm/m · 57.1 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-T1212V24-Crgb-A-10W', '{"config_code": "NS-T1212V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 59 lm/m · 17.8 lm/W · 50 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-T1615
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1615', 'ns-t1615', 'NS-T1615 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 37, 'Top-bend silicone LED neon flex for architectural runs.', 'NS-T1615 is a top-bend silicone LED neon flex profile with a 16 mm by 15 mm cross section, DC 24 V input, and published single-color, tunable-white, RGBW, DMX, and SPI performance configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NS-T1615 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend silicone LED neon flex for architectural runs.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1615 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T1615V24-Cx-G-5W', '{"config_code": "NS-T1615V24-Cx-G", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 308 lm/m · 61.6 lm/W · 50 mm · 10 m"}'::jsonb, 1),
    ('NS-T1615V24-Cx-G-10W', '{"config_code": "NS-T1615V24-Cx-G", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 587 lm/m · 58.7 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NS-T1615V24-Cx-G-15W', '{"config_code": "NS-T1615V24-Cx-G", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 840 lm/m · 56 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-T1615V24-CCx-G-5W', '{"config_code": "NS-T1615V24-CCx-G", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 253 lm/m · 50.7 lm/W · 50 mm · 27 m"}'::jsonb, 4),
    ('NS-T1615V24-CCx-G-10W', '{"config_code": "NS-T1615V24-CCx-G", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 483 lm/m · 48.3 lm/W · 50 mm · 18 m"}'::jsonb, 5),
    ('NS-T1615V24-CCx-G-15W', '{"config_code": "NS-T1615V24-CCx-G", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 691 lm/m · 46.1 lm/W · 50 mm · 12 m"}'::jsonb, 6),
    ('NS-T1615V24-Ca-G-11W', '{"config_code": "NS-T1615V24-Ca-G", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 9.5 W/m · 710 lm/m · 74.7 lm/W · 71.4 mm · 5 m"}'::jsonb, 7),
    ('NS-T1615V24-Crgb-A-10W', '{"config_code": "NS-T1615V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 60 lm/m · 18.1 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-T1615V24-CCrgb-A-11W', '{"config_code": "NS-T1615V24-CCrgb-A", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CC", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.6 W/m · 54 lm/m · 15 lm/W · 125 mm · 13 m"}'::jsonb, 9),
    ('NS-T1615V24MINI-Cx-G-10W', '{"config_code": "NS-T1615V24MINI-Cx-G", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 580 lm/m · 58 lm/W · 8.3 mm · 5 m"}'::jsonb, 10),
    ('NS-T1615V24-Crgbwx-A-15W', '{"config_code": "NS-T1615V24-Crgbwx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 67 lm/m · 17.8 lm/W · 83.3 mm · 5 m"}'::jsonb, 11),
    ('NS-T1615V24-CCrgbwx-A-15W', '{"config_code": "NS-T1615V24-CCrgbwx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 4000K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.6 W/m · 57 lm/m · 16 lm/W · 125 mm · 10 m"}'::jsonb, 12),
    ('NS-T1615V24-Crgbwx-UCS512C1L-8P-A-15W', '{"config_code": "NS-T1615V24-Crgbwx-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 41 lm/m · 8.2 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 13)
) as v(sku, options, position);

-- NS-T1617
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1617', 'ns-t1617', 'NS-T1617 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 38, 'Top-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section.', 'NS-T1617 is a top-bend silicone LED neon flex profile with a 16 mm by 17 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its vertical-bending construction provides uniform, dimmable light. Production lengths reach 30 m and support small cutting increments for configurable lengths. An optional matt treatment provides a smooth, dust-resistant surface and can reduce finished-product color variation to 3 SDCM steps.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-T1617 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 16 mm by 17 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1617 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimmable, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', true, array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–32 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T1617V24-Cx-A-5W', '{"config_code": "NS-T1617V24-Cx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 307 lm/m · 61.3 lm/W · 50 mm · 9 m"}'::jsonb, 1),
    ('NS-T1617V24-Cx-A-10W', '{"config_code": "NS-T1617V24-Cx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 600 lm/m · 60 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NS-T1617V24-Cx-A-15W', '{"config_code": "NS-T1617V24-Cx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 864 lm/m · 57.6 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NS-T1617V24-CCx-A-5W', '{"config_code": "NS-T1617V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 256 lm/m · 51.2 lm/W · 50 mm · 24 m"}'::jsonb, 4),
    ('NS-T1617V24-CCx-A-10W', '{"config_code": "NS-T1617V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 487 lm/m · 48.7 lm/W · 50 mm · 15 m"}'::jsonb, 5),
    ('NS-T1617V24-CCx-A-15W', '{"config_code": "NS-T1617V24-CCx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+100/−100 K) · — · — · CRI ≥90 · 702 lm/m · 46.8 lm/W · 50 mm · 12 m"}'::jsonb, 6),
    ('NS-T1617V24-Ca-A-11W', '{"config_code": "NS-T1617V24-Ca-A", "voltage": "DC 24 V", "power": "11 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 10 W/m · 780 lm/m · 78 lm/W · 71.4 mm · 5 m"}'::jsonb, 7),
    ('NS-T1617V24-Crgb-A-10W', '{"config_code": "NS-T1617V24-Crgb-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 72 lm/m · 21.9 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-T1617V24-Crgbwx-A-15W', '{"config_code": "NS-T1617V24-Crgbwx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 83 lm/m · 22 lm/W · 83.3 mm · 5 m"}'::jsonb, 9),
    ('NS-T1617V24-Crgbwx-UCS512C1L-8P-A-15W', '{"config_code": "NS-T1617V24-Crgbwx-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 59 lm/m · 11.8 lm/W · 125 mm · 5 m · 8 px/m · UCS512C1L"}'::jsonb, 10)
) as v(sku, options, position);

-- NS-T1617F
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1617F', 'ns-t1617f', 'NS-T1617F LED Neon Flex', 'Full Spectrum Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 39, 'Top-bend IP67 silicone LED neon flex built on full-spectrum LEDs that simulate sunlight: CRI ≥97 with TM-30 Rf ≥95 and Rg ≥98, 15 W/m at 24 V, six whites from 2600 K to 5000 K.', 'NS-T1617F is the top-bend model of Full Spectrum Neon: a 16 mm by 17 mm silicone LED neon flex built on full-spectrum LEDs that simulate the spectrum of sunlight, for retail, hospitality, galleries and other spaces where color has to read true. Every color temperature is rated CRI (Ra) ≥97, with TM-30 fidelity Rf ≥95 and gamut Rg ≥98, and all fifteen CRI test colors R1 to R15, saturated red R9 included, at ≥90. Six whites are available, 2600 K, 2900 K, 3200 K, 3800 K, 4500 K and 5000 K, from single-bin LEDs. It runs on 24 V constant voltage at 15 W/m with up to 1173 lm/m (78.2 lm/W), a 50 mm cutting unit and runs of up to 5 m from one end with the standard 30 cm cable; the maximum ambient temperature is 35 °C. The co-extruded IP67 silicone body bends vertically down to a 200 mm diameter with a uniform illuminated surface, and resists UV, yellowing, solvents, salt water and abrasion with an IK10 impact rating; a matt surface treatment is optional and production lengths reach 30 m. Dimmable with a dimmer matched to the rated voltage; LM-80 compliant LEDs with a life over 30,000 hours.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Full Spectrum Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-T1617F LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex built on full-spectrum LEDs that simulate sunlight: CRI ≥97 with TM-30 Rf ≥95 and Rg ≥98, 15 W/m at 24 V, six whites…', array['full spectrum neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1617f led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2600, 5000, 97, 994, 15, 'DC 24 V', 'IP67', true, 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "15 W/m", "color_temperatures": "2600K, 2900K, 3200K, 3800K, 4500K, 5000K", "min_bend_diameter": "200 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "config_code": "NS-T1617FV24-Cx-A", "photometric": "2600K (+150/−150 K) · CRI ≥97 · 994 lm/m · 66.3 lm/W · 50 mm · 5 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'full-spectrum-neon'), true from p
)
select 1 from p;

-- NS-T1617LR
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T1617LR', 'ns-t1617lr', 'NS-T1617LR LED Neon Flex', 'Long Run Neon · Top Bend · IP67', 'QLS', 'draft', 'simple', false, 40, 'Top-bend silicone LED neon flex that runs up to 24 m from one 24 V feed: anti-breakage PCB with a conductive backplane, 10 W/m, IP67.', 'NS-T1617LR is the top-bend model of LONG RUN Neon: a 16 mm by 17 mm silicone LED neon flex that runs up to 24 m from a single 24 V feed at 10 W/m, compared with 15 m for the standard NS-T1617 at the same light output. Fewer feed points mean fewer cables and joints on long façade outlines, cove runs and corridors. The reach comes from an anti-breakage PCB with a 2-in-1 construction: a built-in anti-tensile PC line that takes the strain, and a conductive backplane that carries current alongside the circuit. The backplane lowers voltage drop along the run, lets more current through, draws heat away from the LEDs and keeps the strip conducting as a backup path if the PCB ever cracks. Single-color white from 1800 K to 6500 K at CRI ≥90 with single-bin LEDs and 3-step SDCM from 2700 K to 4000 K, constant-current drive, a 50 mm cutting unit, vertical bending down to a 200 mm diameter and production lengths up to 30 m. The co-extruded IP67 silicone body resists UV, yellowing, solvents, salt water and abrasion, is IK10 rated and is PWM dimmable (constant-current dimmer output below 2 kHz); LED life over 50,000 hours.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Long Run Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NS-T1617LR LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend silicone LED neon flex that runs up to 24 m from one 24 V feed: anti-breakage PCB with a conductive backplane, 10 W/m, IP67.', array['long run neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t1617lr led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, lumens_per_m, watts_per_m, voltage, ip_rating, dimmable, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 487, 10, 'DC 24 V', 'IP67', true, array['PWM'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "10 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "24 m", "min_operating_temp": "-25 °C", "config_code": "NS-T1617LRV24-CCx-R", "photometric": "1800K (+100/−100 K) · — · CRI ≥90 · 487 lm/m · 48.7 lm/W · 50 mm · 24 m"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'long-run-neon'), true from p
)
select 1 from p;

-- NS-T2016
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T2016', 'ns-t2016', 'NS-T2016 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 41, 'Top-bend IP67 silicone LED neon flex in a 20 mm by 16 mm cross section.', 'NS-T2016 is a top-bend silicone LED neon flex profile with a 20 mm by 16 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 20, 16, 'NS-T2016 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 20 mm by 16 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t2016 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "20 mm x 16 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T2016V24-CCx-A-5W', '{"config_code": "NS-T2016V24-CCx-A", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 252 lm/m · 50.4 lm/W · 50 mm · 27 m"}'::jsonb, 1),
    ('NS-T2016V24-CCx-A-10W', '{"config_code": "NS-T2016V24-CCx-A", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 480 lm/m · 48 lm/W · 50 mm · 18 m"}'::jsonb, 2),
    ('NS-T2016V24-CCx-A-15W', '{"config_code": "NS-T2016V24-CCx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 687 lm/m · 45.8 lm/W · 50 mm · 12 m"}'::jsonb, 3),
    ('NS-T2016V24-Ca-A (SMD2835)-15W', '{"config_code": "NS-T2016V24-Ca-A (SMD2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 416 lm/m · 55.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NS-T2016V24-Ca-A (SMD3014)-15W', '{"config_code": "NS-T2016V24-Ca-A (SMD3014)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 398 lm/m · 53 lm/W · 50 mm · 5 m"}'::jsonb, 5),
    ('NS-T2016V24-Crgb-A (SMD4040)-15W', '{"config_code": "NS-T2016V24-Crgb-A (SMD4040)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 97 lm/m · 19.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 6),
    ('NS-T2016V24-Crgb-A (SMD5050)-15W', '{"config_code": "NS-T2016V24-Crgb-A (SMD5050)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 97 lm/m · 19.3 lm/W · 83.3 mm · 5 m"}'::jsonb, 7),
    ('NS-T2016V24-Crgbwx-A (SMD5050RGB+2835)-15W', '{"config_code": "NS-T2016V24-Crgbwx-A (SMD5050RGB+2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 74 lm/m · 19.8 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-T2016V24-Crgbwx-A (SMD5050RGBW 4in1)-15W', '{"config_code": "NS-T2016V24-Crgbwx-A (SMD5050RGBW 4in1)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 67 lm/m · 17.8 lm/W · 62.5 mm · 5 m"}'::jsonb, 9),
    ('NS-T2016V24-Crgb-UCS512C1L-8P-A-12W', '{"config_code": "NS-T2016V24-Crgb-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "12 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "control": "DMX512", "photometric": "Single channel · Red · 5 W/m · 44 lm/m · 8.8 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 10),
    ('NS-T2016V24-Crgbwx-UCS512C1L-8P-A-15W', '{"config_code": "NS-T2016V24-Crgbwx-UCS512C1L-8P-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4500K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 43 lm/m · 8.5 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 11)
) as v(sku, options, position);

-- NS-T2020
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T2020', 'ns-t2020', 'NS-T2020 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 42, 'Top-bend IP67 silicone LED neon flex in a 20 mm by 20 mm cross section.', 'NS-T2020 is a top-bend silicone LED neon flex profile with a 20 mm by 20 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, RGBW, and DMX512 configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing combines high transparency and strength with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 20, 20, 'NS-T2020 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 20 mm by 20 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t2020 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP67', array['DMX512'], 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "20 mm x 20 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–35 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T2020V24-CCx-C-5W', '{"config_code": "NS-T2020V24-CCx-C", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 220 lm/m · 44.1 lm/W · 50 mm · 27 m"}'::jsonb, 1),
    ('NS-T2020V24-CCx-C-10W', '{"config_code": "NS-T2020V24-CCx-C", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 420 lm/m · 42 lm/W · 50 mm · 18 m"}'::jsonb, 2),
    ('NS-T2020V24-CCx-C-15W', '{"config_code": "NS-T2020V24-CCx-C", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 1800K–6500K, 3 fixed colors", "photometric": "1800K (+150/−150 K) · — · CRI ≥90 · 601 lm/m · 40.1 lm/W · 50 mm · 12 m"}'::jsonb, 3),
    ('NS-T2020V24-Ca-C (SMD2835)-15W', '{"config_code": "NS-T2020V24-Ca-C (SMD2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 383 lm/m · 51 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NS-T2020V24-Ca-C (SMD3014)-15W', '{"config_code": "NS-T2020V24-Ca-C (SMD3014)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 365 lm/m · 48.7 lm/W · 50 mm · 5 m"}'::jsonb, 5),
    ('NS-T2020V24-Crgb-C (SMD4040)-15W', '{"config_code": "NS-T2020V24-Crgb-C (SMD4040)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 91 lm/m · 18.1 lm/W · 62.5 mm · 5 m"}'::jsonb, 6),
    ('NS-T2020V24-Crgb-C (SMD5050)-15W', '{"config_code": "NS-T2020V24-Crgb-C (SMD5050)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 89 lm/m · 17.8 lm/W · 83.3 mm · 5 m"}'::jsonb, 7),
    ('NS-T2020V24-Crgbwx-C (SMD5050RGB+2835)-15W', '{"config_code": "NS-T2020V24-Crgbwx-C (SMD5050RGB+2835)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 69 lm/m · 18.3 lm/W · 83.3 mm · 5 m"}'::jsonb, 8),
    ('NS-T2020V24-Crgbwx-C (SMD5050RGBW 4in1)-15W', '{"config_code": "NS-T2020V24-Crgbwx-C (SMD5050RGBW 4in1)", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.8 W/m · 61 lm/m · 16.2 lm/W · 62.5 mm · 5 m"}'::jsonb, 9),
    ('NS-T2020V24-Crgb-UCS512C1L-8P-C-12W', '{"config_code": "NS-T2020V24-Crgb-UCS512C1L-8P-C", "voltage": "DC 24 V", "power": "12 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "control": "DMX512", "photometric": "Single channel · Red · 5 W/m · 42 lm/m · 8.3 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 10),
    ('NS-T2020V24-Crgbwx-UCS512C1L-8P-C-15W', '{"config_code": "NS-T2020V24-Crgbwx-UCS512C1L-8P-C", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4500K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 37 lm/m · 7.3 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 11)
) as v(sku, options, position);

-- NS-T3020
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T3020', 'ns-t3020', 'NS-T3020 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 43, 'Top-bend IP67 silicone LED neon flex in a 30 mm by 20 mm cross section.', 'NS-T3020 is a top-bend silicone LED neon flex profile with a 30 mm by 20 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, and RGBW configurations. Its optical distribution structure produces a uniform illuminated surface without shadows. The integrated-extrusion Dow SILASTIC ET-7021 silicone housing provides high transparency and strength, with IP67 resistance to salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 30, 20, 'NS-T3020 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 30 mm by 20 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t3020 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2100, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "30 mm x 20 mm", "power_options": "20 W/m", "color_temperatures": "2100K, 2400K, 2700K, 3000K, 3500K, 3700K, 4000K, 5000K, 6500K", "min_bend_diameter": "300 mm", "max_run_length": "5–9 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T3020V24-CCx-A-20W', '{"config_code": "NS-T3020V24-CCx-A", "voltage": "DC 24 V", "power": "20 W/m", "driver": "CC", "spec": "White 2100K–6500K, 5 fixed colors", "photometric": "2100K (+150/−150 K) · — · CRI ≥90 · 1020 lm/m · 51 lm/W · 50 mm · 9 m"}'::jsonb, 1),
    ('NS-T3020V24-Ca-A-20W', '{"config_code": "NS-T3020V24-Ca-A", "voltage": "DC 24 V", "power": "20 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 10 W/m · 610 lm/m · 61 lm/W · 41.6 mm · 5 m"}'::jsonb, 2),
    ('NS-T3020V24-Crgb-A-20W', '{"config_code": "NS-T3020V24-Crgb-A", "voltage": "DC 24 V", "power": "20 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 6.6 W/m · 133 lm/m · 20 lm/W · 41.6 mm · 5 m"}'::jsonb, 3),
    ('NS-T3020V24-Crgbwx-A-20W', '{"config_code": "NS-T3020V24-Crgbwx-A", "voltage": "DC 24 V", "power": "20 W/m", "driver": "CV", "spec": "White 2400K–5000K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 5 W/m · 95 lm/m · 19 lm/W · 41.6 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NS-T5025
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NS-T5025', 'ns-t5025', 'NS-T5025 LED Neon Flex', 'Standard Neon · Top Bend · IP67', 'QLS', 'draft', 'variable', false, 44, 'Top-bend IP67 silicone LED neon flex in a 50 mm by 25 mm cross section.', 'NS-T5025 is a top-bend silicone LED neon flex profile with a 50 mm by 25 mm cross section, DC 24 V input, and published single-color, tunable-white, RGB, and RGBW configurations. Its optical distribution structure produces a uniform illuminated surface without shadows, while the silicone construction provides good toughness and a simple appearance. The IP67 housing resists salt solution, acids, alkalis, and UV.', array['IP67','DC 24 V','Top bend','5-year warranty'], array['Standard Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 50, 25, 'NS-T5025 LED Neon Flex IP67 DC 24 V | QLS', 'Top-bend IP67 silicone LED neon flex in a 50 mm by 25 mm cross section.', array['standard neon','silicone LED neon flex','IP67','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'ns-t5025 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP67', 'Silicone', 'Milky White', 5, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP67 is suitable for splash zones (bathrooms and kitchens) per AS/NZS 60598.1; permitted outdoors when correctly sealed. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "50 mm x 25 mm", "power_options": "15 W/m", "color_temperatures": "2700K, 3000K, 4000K, 6000K, 6500K", "min_bend_diameter": "500 mm", "max_run_length": "5–12 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'standard-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NS-T5025V24-CCx-A-15W', '{"config_code": "NS-T5025V24-CCx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 2700K–6000K, 6 fixed colors", "photometric": "2700K (+150/−150 K) · — · CRI ≥90 · 792 lm/m · 52.8 lm/W · 50 mm · 12 m"}'::jsonb, 1),
    ('NS-T5025V24-Ca-A-15W', '{"config_code": "NS-T5025V24-Ca-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 390 lm/m · 52.1 lm/W · 41.7 mm · 5 m"}'::jsonb, 2),
    ('NS-T5025V24-Crgb-A-15W', '{"config_code": "NS-T5025V24-Crgb-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 85 lm/m · 17.1 lm/W · 41.7 mm · 5 m"}'::jsonb, 3),
    ('NS-T5025V24-Crgbwx-A-15W', '{"config_code": "NS-T5025V24-Crgbwx-A", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6000K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 64 lm/m · 17.1 lm/W · 41.7 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NW-S0612-PU
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-S0612-PU', 'nw-s0612-pu', 'NW-S0612-PU LED Neon Flex', 'PU IP68 Neon · Side Bend · IP68', 'QLS', 'draft', 'variable', false, 45, 'PU-jacketed side-bend IP68 LED neon flex in a slim 6 mm by 12 mm profile for pools and water features, DC 24 V, 8 W/m.', 'NW-S0612-PU is a slim side-bend LED neon flex profile in a PU jacket rated IP68 for permanent underwater use in swimming pools and water features, with a 6 mm by 12 mm cross section, DC 24 V input, and published single-color, tunable-white and RGB configurations at 8 W/m. The PU material resists yellowing, salt water, weak acids and alkalis and gives effective protection against chlorine; the milky-white body lights as one soft, even line without visible spots. Lengths are completed at the factory in multiples of the cutting unit so the IP68 seal stays intact, with single-ended or double-ended cable outlets.', array['IP68','DC 24 V','Side bend','3-year warranty'], array['PU IP68 Neon','PU'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 6, 12, 'NW-S0612-PU LED Neon Flex IP68 DC 24 V | QLS', 'PU-jacketed side-bend IP68 LED neon flex in a slim 6 mm by 12 mm profile for pools and water features, DC 24 V, 8 W/m.', array['pu ip68 neon','silicone LED neon flex','IP68','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-s0612-pu led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2500, 6500, 90, 'DC 24 V', 'IP68', 'PU', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "6 mm x 12 mm", "power_options": "8 W/m", "color_temperatures": "2500K, 2700K, 3000K, 3500K, 4000K, 4500K, 5700K, 6500K", "min_bend_diameter": "60 mm", "max_run_length": "5 m", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'pu-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-S0612V24IP68P-Cx-8W', '{"config_code": "NW-S0612V24IP68P-Cx", "voltage": "DC 24 V", "power": "8 W/m", "driver": "CV", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 364 lm/m · 45.6 lm/W · 50 mm · 5 m"}'::jsonb, 1),
    ('NW-S0612V24IP68P-Ca-8W', '{"config_code": "NW-S0612V24IP68P-Ca", "voltage": "DC 24 V", "power": "8 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 4 W/m · 132 lm/m · 33 lm/W · 50 mm · 5 m"}'::jsonb, 2),
    ('NW-S0612V24IP68P-Crgb-8W', '{"config_code": "NW-S0612V24IP68P-Crgb", "voltage": "DC 24 V", "power": "8 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 2.7 W/m · 35 lm/m · 13.1 lm/W · 50 mm · 5 m"}'::jsonb, 3)
) as v(sku, options, position);

-- NW-S1220-PU
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-S1220-PU', 'nw-s1220-pu', 'NW-S1220-PU LED Neon Flex', 'PU IP68 Neon · Side Bend · IP68', 'QLS', 'draft', 'variable', false, 46, 'PU-jacketed side-bend IP68 LED neon flex in a 12 mm by 20 mm profile for pools and water features, DC 24 V, 5 to 15 W/m.', 'NW-S1220-PU is a side-bend LED neon flex profile in a PU jacket rated IP68 for permanent underwater use in swimming pools and water features, with a 12 mm by 20 mm cross section and DC 24 V input. Published configurations cover constant-current single-color white at 5, 10 or 15 W/m, plus tunable-white, RGB and RGBW at 15 W/m. The PU material resists yellowing, salt water, weak acids and alkalis and gives effective protection against chlorine; the milky-white body lights as one soft, even line without visible spots. Lengths are completed at the factory in multiples of the cutting unit so the IP68 seal stays intact, with single-ended or double-ended cable outlets.', array['IP68','DC 24 V','Side bend','3-year warranty'], array['PU IP68 Neon','PU'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 12, 20, 'NW-S1220-PU LED Neon Flex IP68 DC 24 V | QLS', 'PU-jacketed side-bend IP68 LED neon flex in a 12 mm by 20 mm profile for pools and water features, DC 24 V, 5 to 15 W/m.', array['pu ip68 neon','silicone LED neon flex','IP68','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-s1220-pu led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2500, 6500, 90, 'DC 24 V', 'IP68', 'PU', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "12 mm x 20 mm", "power_options": "5–15 W/m", "color_temperatures": "2500K, 2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 5700K, 6500K", "min_bend_diameter": "300 mm", "max_run_length": "5–23 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'pu-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-S1220V24IP68P-CCx-5W', '{"config_code": "NW-S1220V24IP68P-CCx", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 206 lm/m · 41.3 lm/W · 41.6 mm · 23 m"}'::jsonb, 1),
    ('NW-S1220V24IP68P-CCx-10W', '{"config_code": "NW-S1220V24IP68P-CCx", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 400 lm/m · 40.1 lm/W · 41.6 mm · 16 m"}'::jsonb, 2),
    ('NW-S1220V24IP68P-CCx-15W', '{"config_code": "NW-S1220V24IP68P-CCx", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 601 lm/m · 40.1 lm/W · 41.6 mm · 12 m"}'::jsonb, 3),
    ('NW-S1220V24IP68P-Ca-15W', '{"config_code": "NW-S1220V24IP68P-Ca", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 272 lm/m · 36.3 lm/W · 50 mm · 5 m"}'::jsonb, 4),
    ('NW-S1220V24IP68P-Crgb-15W', '{"config_code": "NW-S1220V24IP68P-Crgb", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 74 lm/m · 15 lm/W · 71.4 mm · 5 m"}'::jsonb, 5),
    ('NW-S1220V24IP68P-Crgbwx-15W', '{"config_code": "NW-S1220V24IP68P-Crgbwx", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–5700K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 62 lm/m · 16.6 lm/W · 71.4 mm · 5 m"}'::jsonb, 6)
) as v(sku, options, position);

-- NW-S1617-UL676
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-S1617-UL676', 'nw-s1617-ul676', 'NW-S1617-UL676 LED Neon Flex', 'UL676 IP68 Neon · Side Bend · IP68', 'QLS', 'draft', 'variable', false, 47, 'UL 676 certified side-bend IP68 silicone LED neon flex for pools, 16 mm by 17 mm, DC 24 V, 5 to 15 W/m.', 'NW-S1617-UL676 is a side-bend silicone LED neon flex profile certified to UL 676 for underwater luminaires in the United States and Canada, with a 16 mm by 17 mm cross section and DC 24 V input. The strip bends horizontally in the mounting plane while the emitting face keeps facing the viewer. Advanced sealing and an integrated moulding process give IP68 protection to 5 m water depth, and the chlorine-resistant silicone formula (≤5 ppm) holds up in swimming pools. Published configurations cover single-color white from 1800 K to 6500 K at CRI ≥90 and six fixed colours at 5, 10 or 15 W/m, RGBW at 15 W/m, and an RGBW pixel DMX512 version with UCS512C1L drivers at 8 pixels per metre. The optical distribution structure gives uniform illumination with no transparent window and no light leakage, in a smooth matte finish; LED life over 50,000 hours.', array['IP68','DC 24 V','Side bend','3-year warranty'], array['UL676 IP68 Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17.1, 'NW-S1617-UL676 LED Neon Flex IP68 DC 24 V | QLS', 'UL 676 certified side-bend IP68 silicone LED neon flex for pools, 16 mm by 17 mm, DC 24 V, 5 to 15 W/m.', array['ul676 ip68 neon','silicone LED neon flex','IP68','DC 24 V','side bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-s1617-ul676 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP68', array['DMX512'], 'Silicone', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. UL 676 certification supports pool and spa installations; still requires RCM marking for the Australian market. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Side Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17.1 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–15 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ul676-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-S1617V24IP68S-Cx-E-5W', '{"config_code": "NW-S1617V24IP68S-Cx-E", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 278 lm/m · 55.6 lm/W · 50 mm · 10 m"}'::jsonb, 1),
    ('NW-S1617V24IP68S-Cx-E-10W', '{"config_code": "NW-S1617V24IP68S-Cx-E", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 530 lm/m · 53 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NW-S1617V24IP68S-Cx-E-15W', '{"config_code": "NW-S1617V24IP68S-Cx-E", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 758 lm/m · 50.5 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NW-S1617V24IP68S-Crgbwx-E-15W', '{"config_code": "NW-S1617V24IP68S-Crgbwx-E", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 65 lm/m · 17.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NW-S1617V24IP68S-Crgbwx-UCS512C1L-8P-E-15W', '{"config_code": "NW-S1617V24IP68S-Crgbwx-UCS512C1L-8P-E", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 46 lm/m · 9.2 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 5)
) as v(sku, options, position);

-- NW-T1010-PU
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-T1010-PU', 'nw-t1010-pu', 'NW-T1010-PU LED Neon Flex', 'PU IP68 Neon · Top Bend · IP68', 'QLS', 'draft', 'variable', false, 48, 'PU-jacketed top-bend IP68 LED neon flex in a 10 mm by 10 mm profile for pools and water features, DC 24 V, 5 or 10 W/m.', 'NW-T1010-PU is a compact top-bend LED neon flex profile in a PU jacket rated IP68 for permanent underwater use in swimming pools and water features, with a 10 mm by 10 mm cross section and DC 24 V input. Published configurations cover constant-current single-color white at 5 or 10 W/m, plus tunable-white and RGB at 10 W/m. The PU material resists yellowing, salt water, weak acids and alkalis and gives effective protection against chlorine; the milky-white body lights as one soft, even line without visible spots. Single-ended or double-ended cable outlets are available.', array['IP68','DC 24 V','Top bend','3-year warranty'], array['PU IP68 Neon','PU'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 10, 10, 'NW-T1010-PU LED Neon Flex IP68 DC 24 V | QLS', 'PU-jacketed top-bend IP68 LED neon flex in a 10 mm by 10 mm profile for pools and water features, DC 24 V, 5 or 10 W/m.', array['pu ip68 neon','silicone LED neon flex','IP68','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-t1010-pu led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2500, 6500, 90, 'DC 24 V', 'IP68', 'PU', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "10 mm x 10 mm", "power_options": "5–10 W/m", "color_temperatures": "2500K, 2700K, 3000K, 3500K, 4000K, 4500K, 5700K, 6500K", "min_bend_diameter": "150 mm", "max_run_length": "5–19 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'pu-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-T1010V24IP68P-CCx-5W', '{"config_code": "NW-T1010V24IP68P-CCx", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 307 lm/m · 61.4 lm/W · 41.6 mm · 19 m"}'::jsonb, 1),
    ('NW-T1010V24IP68P-CCx-10W', '{"config_code": "NW-T1010V24IP68P-CCx", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2500K–5700K", "photometric": "2500K (+150/−150 K) · CRI ≥90 · 617 lm/m · 61.7 lm/W · 41.6 mm · 12 m"}'::jsonb, 2),
    ('NW-T1010V24IP68P-Ca-10W', '{"config_code": "NW-T1010V24IP68P-Ca", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 5 W/m · 282 lm/m · 56.4 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NW-T1010V24IP68P-Crgb-10W', '{"config_code": "NW-T1010V24IP68P-Crgb", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 3.3 W/m · 75 lm/m · 22.9 lm/W · 50 mm · 5 m"}'::jsonb, 4)
) as v(sku, options, position);

-- NW-T1615-PU
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-T1615-PU', 'nw-t1615-pu', 'NW-T1615-PU LED Neon Flex', 'PU IP68 Neon · Top Bend · IP68', 'QLS', 'draft', 'variable', false, 49, 'PU-jacketed top-bend IP68 LED neon flex in a 16 mm by 15 mm profile for pools and water features, DC 24 V, 5 to 15 W/m.', 'NW-T1615-PU is a top-bend LED neon flex profile in a PU jacket rated IP68 for permanent underwater use in swimming pools and water features, with a 16 mm by 15 mm cross section and DC 24 V input. Published configurations cover constant-current single-color white at 5, 10 or 15 W/m, plus tunable-white, RGB and RGBW at 15 W/m. The PU material resists yellowing, salt water, weak acids and alkalis and gives effective protection against chlorine; the milky-white body lights as one soft, even line without visible spots. Lengths are completed at the factory in multiples of the cutting unit so the IP68 seal stays intact, with single-ended or double-ended cable outlets.', array['IP68','DC 24 V','Top bend','3-year warranty'], array['PU IP68 Neon','PU'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 15, 'NW-T1615-PU LED Neon Flex IP68 DC 24 V | QLS', 'PU-jacketed top-bend IP68 LED neon flex in a 16 mm by 15 mm profile for pools and water features, DC 24 V, 5 to 15 W/m.', array['pu ip68 neon','silicone LED neon flex','IP68','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-t1615-pu led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 2700, 6500, 90, 'DC 24 V', 'IP68', 'PU', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 15 mm", "power_options": "5–15 W/m", "color_temperatures": "2700K, 3000K, 3500K, 4000K, 4500K, 5000K, 5700K, 6500K", "min_bend_diameter": "300 mm", "max_run_length": "5–26 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'pu-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-T1615V24IP68P-CCx-5W', '{"config_code": "NW-T1615V24IP68P-CCx", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CC", "spec": "White 2700K–6500K", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 305 lm/m · 61.2 lm/W · 41.6 mm · 26 m"}'::jsonb, 1),
    ('NW-T1615V24IP68P-CCx-10W', '{"config_code": "NW-T1615V24IP68P-CCx", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CC", "spec": "White 2700K–6500K", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 616 lm/m · 61.6 lm/W · 41.6 mm · 18 m"}'::jsonb, 2),
    ('NW-T1615V24IP68P-CCx-15W', '{"config_code": "NW-T1615V24IP68P-CCx", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CC", "spec": "White 2700K–6500K", "photometric": "2700K (+150/−150 K) · CRI ≥90 · 870 lm/m · 58 lm/W · 41.6 mm · 14 m"}'::jsonb, 3),
    ('NW-T1615V24IP68P-Ca-15W', '{"config_code": "NW-T1615V24IP68P-Ca", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K", "photometric": "Single channel · 2700K (+150/−150 K) · CRI ≥90 · 7.5 W/m · 392 lm/m · 52.3 lm/W · 50 mm · 5 m"}'::jsonb, 4),
    ('NW-T1615V24IP68P-Crgb-15W', '{"config_code": "NW-T1615V24IP68P-Crgb", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "3 fixed colors, RGB", "photometric": "Single channel · Red · 5 W/m · 103 lm/m · 20.6 lm/W · 71.4 mm · 5 m"}'::jsonb, 5),
    ('NW-T1615V24IP68P-Crgbwx-15W', '{"config_code": "NW-T1615V24IP68P-Crgbwx", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 83 lm/m · 22.4 lm/W · 71.4 mm · 5 m"}'::jsonb, 6)
) as v(sku, options, position);

-- NW-T1617-UL676
with p as (
  insert into public.products (sku, slug, name, subtitle, brand, status, product_type, is_featured, position, short_description, description, highlights, tags, currency, price_on_request, purchasable_online, tax_class, min_order_qty, sold_by_length, unit, track_inventory, stock_qty, backorder_policy, width_mm, height_mm, seo_title, seo_description, seo_keywords, focus_keyword, noindex, nofollow)
  values ('NW-T1617-UL676', 'nw-t1617-ul676', 'NW-T1617-UL676 LED Neon Flex', 'UL676 IP68 Neon · Top Bend · IP68', 'QLS', 'draft', 'variable', false, 50, 'UL 676 certified top-bend IP68 silicone LED neon flex for pools, 16 mm by 17 mm, DC 24 V, 5 to 15 W/m.', 'NW-T1617-UL676 is a top-bend silicone LED neon flex profile certified to UL 676 for underwater luminaires in the United States and Canada, with a 16 mm by 17 mm cross section and DC 24 V input. Advanced sealing and an integrated moulding process give IP68 protection to 5 m water depth, and the chlorine-resistant silicone formula (≤5 ppm) holds up in swimming pools. Published configurations cover single-color white from 1800 K to 6500 K at CRI ≥90 and six fixed colours at 5, 10 or 15 W/m, RGBW at 15 W/m, and an RGBW pixel DMX512 version with UCS512C1L drivers at 8 pixels per metre. The optical distribution structure gives uniform illumination with no transparent window and no light leakage, in a smooth matte finish; LED life over 50,000 hours.', array['IP68','DC 24 V','Top bend','3-year warranty'], array['UL676 IP68 Neon','Silicone'], 'AUD', true, false, 'standard', 1, true, 'm', false, 0, 'deny', 16, 17, 'NW-T1617-UL676 LED Neon Flex IP68 DC 24 V | QLS', 'UL 676 certified top-bend IP68 silicone LED neon flex for pools, 16 mm by 17 mm, DC 24 V, 5 to 15 W/m.', array['ul676 ip68 neon','silicone LED neon flex','IP68','DC 24 V','top bend','RCM approved','Australian compliant','AS/NZS 60598.1'], 'nw-t1617-ul676 led neon flex', false, false)
  on conflict (sku) do nothing
  returning id
),
s as (
  insert into public.product_specs (product_id, cct_min, cct_max, cri, voltage, ip_rating, dimming_protocol, material, finish, warranty_years, certifications, compliance_notes, extra)
  select id, 1800, 6500, 90, 'DC 24 V', 'IP68', array['DMX512'], 'Silicone', 'Milky White', 3, array['RCM'], 'RCM (Regulatory Compliance Mark) required for sale in Australia. IP68 rated for permanent underwater use. Australian pool and spa regulations apply: silicone-jacketed models are rated to 5 m immersion, PU-jacketed models to 3 m (NSW). RCD protection and pool-barrier compliance are mandatory. DC low-voltage variant — a RCM-marked 24 V driver with an Australian plug/tail (AS/NZS 3112) is required. UL 676 certification supports pool and spa installations; still requires RCM marking for the Australian market. Australian Consumer Law applies: a minimum 1-year statutory warranty sits in addition to the manufacturer''s published warranty.', '{"bend_direction": "Top Bend", "housing_color": "Milky White", "cross_section": "16 mm x 17 mm", "power_options": "5–15 W/m", "color_temperatures": "1800K, 2100K, 2400K, 2700K, 3000K, 3500K, 4000K, 5000K, 6500K", "min_bend_diameter": "200 mm", "max_run_length": "5–15 m (configuration-specific)", "min_operating_temp": "-25 °C", "fixed_colors": "Red, Green, Blue, Yellow, Orange, Pink"}'::jsonb from p
),
c as (
  insert into public.product_categories (product_id, category_id, is_primary)
  select p.id, (select id from public.categories where slug = 'ul676-ip68-neon'), true from p
)
insert into public.product_variants (product_id, sku, options, position)
select p.id, v.sku, v.options, v.position from p, (values
    ('NW-T1617V24IP68S-Cx-D-5W', '{"config_code": "NW-T1617V24IP68S-Cx-D", "voltage": "DC 24 V", "power": "5 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 316 lm/m · 63.3 lm/W · 50 mm · 10 m"}'::jsonb, 1),
    ('NW-T1617V24IP68S-Cx-D-10W', '{"config_code": "NW-T1617V24IP68S-Cx-D", "voltage": "DC 24 V", "power": "10 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 603 lm/m · 60.3 lm/W · 50 mm · 7 m"}'::jsonb, 2),
    ('NW-T1617V24IP68S-Cx-D-15W', '{"config_code": "NW-T1617V24IP68S-Cx-D", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 1800K–6500K, 6 fixed colors", "photometric": "1800K (+150/−150 K) · — · — · CRI ≥90 · 863 lm/m · 57.5 lm/W · 50 mm · 5 m"}'::jsonb, 3),
    ('NW-T1617V24IP68S-Crgbwx-D-15W', '{"config_code": "NW-T1617V24IP68S-Crgbwx-D", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 2700K–6500K, 3 fixed colors, RGBW", "photometric": "Single channel · — · Red · — · 3.7 W/m · 69 lm/m · 18.4 lm/W · 62.5 mm · 5 m"}'::jsonb, 4),
    ('NW-T1617V24IP68S-Crgbwx-UCS512C1L-8P-D-15W', '{"config_code": "NW-T1617V24IP68S-Crgbwx-UCS512C1L-8P-D", "voltage": "DC 24 V", "power": "15 W/m", "driver": "CV", "spec": "White 4000K, 3 fixed colors, RGBW", "control": "DMX512", "photometric": "Single channel · — · Red · — · 5 W/m · 54 lm/m · 10.7 lm/W · 125 mm · 7 m · 8 px/m · UCS512C1L"}'::jsonb, 5)
) as v(sku, options, position);
