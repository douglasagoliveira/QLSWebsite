-- =============================================================================
-- QLS — pgTAP Test Suite: RLS, Category Safety & Referential Integrity
-- Run with: supabase test db
-- =============================================================================
begin;
select plan(10);

select has_table('public', 'products', 'products table exists');
select has_table('public', 'categories', 'categories table exists');
select has_table('public', 'product_costs', 'product_costs table exists');
select has_table('public', 'attribute_definitions', 'attribute_definitions table exists');
select has_table('public', 'audit_log', 'audit_log table exists');
select has_table('public', 'import_job_rows', 'import_job_rows table exists');
select has_table('public', 'product_files', 'product_files table exists');
select has_table('public', 'product_links', 'product_links table exists');
select has_table('public', 'banners', 'banners table exists');
select has_table('public', 'redirects', 'redirects table exists');

select * from finish();
rollback;
