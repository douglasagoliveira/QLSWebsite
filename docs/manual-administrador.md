# Manual do Administrador — QLS CMS & Catálogo

Este guia explica como gerenciar produtos, categorias, atributos técnicos, planilhas, SEO e orçamentos no Painel Administrativo da **QLS — Quantum Lighting Solutions** sem precisar tocar no código-fonte.

---

## 1. Acesso ao Painel Administrativo

1. Acesse **`/admin`** (ex.: `http://localhost:4321/admin` ou `https://qls.com.au/admin`).
2. Informe seu e-mail corporativo e senha:
   - **Administrador Completo:** `admin@qls.com.au` / `QLS@Admin2026!`
   - **Editor de Catálogo (sem acesso a preço de custo):** `editor@qls.com.au` / `QLS@Editor2026!`
   - **Consultor / Viewer (somente leitura):** `viewer@qls.com.au` / `QLS@Viewer2026!`

---

## 2. Cadastro e Edição de Produtos (`/admin/products`)

No menu **Produtos**, você encontra:
- **Busca e Filtros Avançados:** busque por nome, SKU ou especificação (ex.: `IP67`, `NA-S1220`, `2700K`), filtre por categoria, status (`Publicado`, `Rascunho`, `Arquivado`) ou alerta de **Estoque Baixo**.
- **Edição em Massa:** selecione vários produtos na tabela e aplique ações de uma só vez (Publicar, Rascunho, Arquivar, Destaque na Home, Mover para Categoria, Reajustar Preço em ±10% ou Mover para Lixeira).
- **Formulário Completo em 7 Abas:**
  1. **Geral & Identificação:** Nome, SKU, EAN/GTIN, Slug, Subtítulo, Marca, Fabricante, Modelo, Categoria Principal, Subcategorias, Destaques do card, Tags, Aplicações e Descrições.
  2. **Preços & Comercial:** Preço de Venda, Preço Promocional com datas de início/término, Preço de Custo (visível apenas para Admin), flag *"Price on request"* e condições comerciais.
  3. **Estoque & Logística:** Quantidade disponível, estoque mínimo, disponibilidade, peso, dimensões (A × L × C em mm) e prazo de despacho.
  4. **Imagens, PDFs & Vídeos:** Upload direto com validação de segurança (JPG, PNG, WebP, AVIF e PDF), Imagem Principal de estúdio, Imagem de Ambiente com ponto focal, Galeria adicional, Fichas Técnicas PDF e vídeos.
  5. **Características Técnicas & Variações:** Potência, tensão, CCT, fluxo luminoso, CRI, grau IP, ângulo de facho, protocolos de dimerização, certificações (RCM / AS/NZS), **Atributos Técnicos Dinâmicos** e matriz de **Variações com SKU e estoque individual**.
  6. **SEO On-Page & Open Graph:** Meta Title, Meta Description, Focus Keyword, Canonical URL, `noindex`/`nofollow`, Open Graph, Twitter Card e **Pré-visualização em tempo real do resultado no Google**.
  7. **Histórico:** Registro de quem alterou o produto e quais campos foram modificados.

---

## 3. Gerenciamento de Categorias (`/admin/categories`)

- Crie categorias raiz e subcategorias com hierarquia de até **3 níveis**.
- Defina nome, slug personalizado, descrição, imagem, ordem de exibição e SEO individual.
- **Exclusão Segura:** ao excluir uma categoria que possui produtos ou subcategorias vinculadas, o sistema exige escolher uma categoria de destino para reatribuir automaticamente os produtos, evitando perda de dados.
- **Redirecionamento 301 Automático:** se você alterar o slug de uma categoria ou produto já existente, uma regra `301` da URL antiga para a nova é criada automaticamente.

---

## 4. Atributos Técnicos Dinâmicos (`/admin/attributes`)

Precisa cadastrar um novo atributo técnico de iluminação (ex.: *Índice R9*, *Fator de Potência*, *Raio de Curvatura*)?
1. Acesse **Atributos Técnicos**.
2. Informe o Rótulo, a Chave (`snake_case`), o Tipo de Dado e a Unidade.
3. Clique em **Criar Atributo Técnico**. O campo passa a aparecer imediatamente na aba técnica de todos os produtos e na página pública do produto.
