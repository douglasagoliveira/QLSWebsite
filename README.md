# QLS — Quantum Lighting Solutions (E-commerce & Headless CMS)

Plataforma de e-commerce de iluminação arquitetônica de alto padrão e painel administrativo (CMS próprio) construída com **Astro 5**, **TypeScript**, **Zod**, **SheetJS (CSV/XLSX)** e **Supabase (Postgres 15 + RLS + Auth + Storage)**.

---

## Funcionalidades Implementadas

- **Loja Pública Dinâmica (Identidade Visual QLS Preservada):**
  - Home (`/`) com destaques dinâmicos, scrollytelling e formulário de orçamento integrado ao banco.
  - Catálogo completo (`/produtos` e `/products`) com fotos de estúdio LEDYi (900×900 otimizadas com nomes SEO) + fotos de aplicação em ambiente, busca instantânea e filtros por categoria.
  - Páginas individuais de produto (`/products/[slug]`) geradas dinamicamente com tabela completa de especificações técnicas, atributos dinâmicos, matriz de variações (202 variações de SKU), notas de conformidade australiana (RCM / AS/NZS 60598.1), download de fichas técnicas PDF e JSON-LD (`Product` + `BreadcrumbList`).
  - Páginas de categorias e subcategorias (`/categories/[slug]`) com JSON-LD (`CollectionPage` + `ItemList`).
- **Painel Administrativo Completo (`/admin`):**
  - **Autenticação & Controle de Acesso por Perfil:** `admin` (acesso total + preço de custo), `editor` (catálogo e importação, sem acesso a custo) e `viewer` (somente leitura).
  - **Dashboard (`/admin`):** KPIs em tempo real (total, publicados, rascunhos, estoque baixo, categorias, variações, orçamentos novos e lixeira) + feed de auditoria.
  - **Produtos (`/admin/products`):** CRUD completo em 7 abas, upload seguro de imagens e PDFs validado por assinatura binária (*magic bytes*), edição em massa, duplicação, pré-visualização de rascunhos (`/admin/preview/[id]`) e exclusão lógica (Lixeira com restauração).
  - **Categorias (`/admin/categories`):** Árvore hierárquica de até 3 níveis com validação anticiclo, SEO individual e exclusão segura com reatribuição de produtos vinculados.
  - **Atributos Técnicos Dinâmicos (`/admin/attributes`):** Criação de novos campos técnicos sem necessidade de alterar código.
  - **Importação e Exportação CSV/XLS/XLSX (`/admin/imports` e `/admin/exports`):** Assistente com download de modelo padronizado, mapeamento de colunas, validação por linha e coluna, correção inline na prévia, detecção de duplicidade por SKU e exportação protegida contra *CSV Formula Injection*.
  - **SEO Técnico Completo:** `/sitemap.xml` dinâmico, `/robots.txt` dinâmico, redirecionamentos `301` automáticos ao alterar slugs (`/admin/redirects`), tags canonical, Open Graph, Twitter Card e página `404` personalizada.

---

## Como Executar Localmente

```bash
pnpm install
cp .env.example .env
pnpm dev          # Inicia em http://localhost:4321
pnpm test         # Executa a suíte de testes automatizados (Vitest)
pnpm build        # Gera o build de produção
```

> **Modo Híbrido Local + Supabase:** O projeto já vem pré-carregado com **15 categorias, 62 produtos (12 da coleção arquitetônica + 50 modelos LED Neon Flex com fotos LEDYi otimizadas), 202 variações e 12 atributos técnicos**. Para conectar ao Supabase em produção, basta preencher `PUBLIC_SUPABASE_URL`, `PUBLIC_SUPABASE_ANON_KEY` e `SUPABASE_SERVICE_ROLE_KEY` no `.env` e aplicar a migration `supabase/migrations/20261125000001_qls_cms_schema.sql` e o `supabase/seed.sql`.

---

## Documentação Adicional

- [Manual do Administrador](file:///d:/AplicacoesWeb/SitesPeo/WebsiteQls/docs/manual-administrador.md)
- [Guia de Importação e Exportação CSV/XLSX](file:///d:/AplicacoesWeb/SitesPeo/WebsiteQls/docs/guia-importacao.md)
