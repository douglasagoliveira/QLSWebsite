# Projeto: Implementação de um CMS e Painel Administrativo para o E-commerce QLS

**Site atual:** [https://qls-website-rust.vercel.app/](https://qls-website-rust.vercel.app/)

Atue como um **Engenheiro de Software Full Stack Sênior, Arquiteto de Sistemas e Especialista em E-commerce, Astro, TypeScript, Banco de Dados e CMS Headless**.

Sua missão é analisar a arquitetura atual do projeto QLS e desenvolver um plano técnico detalhado para transformar o site em um e-commerce totalmente gerenciável, com painel administrativo próprio para cadastrar, editar, importar, organizar e publicar produtos e categorias, sem depender de alterações manuais no código-fonte.

## 1. Diagnóstico da arquitetura atual

Antes de propor qualquer implementação:

- Analise integralmente o projeto Astro existente.
    
- Identifique a estrutura de diretórios, componentes, páginas, layouts e rotas.
    
- Identifique como os produtos e categorias estão atualmente armazenados e renderizados.
    
- Verifique integrações existentes, APIs, banco de dados, serviços externos e infraestrutura de deploy.
    
- Analise como funciona a navegação, busca, filtros, páginas de produtos e categorias.
    
- Identifique quais componentes poderão ser reaproveitados.
    
- Identifique limitações técnicas da arquitetura atual para suportar um catálogo dinâmico.
    

Não proponha substituir toda a estrutura sem antes avaliar o que pode ser preservado.

## 2. Arquitetura do novo sistema

Planeje a implementação de um painel administrativo independente da interface pública do e-commerce.

O sistema deverá permitir que um administrador gerencie todo o catálogo sem precisar acessar o código-fonte, GitHub ou ambiente de desenvolvimento.

Avalie a melhor arquitetura considerando:

- Astro como framework do frontend público.
    
- Backend/API para gerenciamento dos dados.
    
- Banco de dados relacional.
    
- Armazenamento de imagens e arquivos.
    
- Autenticação e controle de acesso administrativo.
    
- Integração entre painel, banco de dados e loja pública.
    
- Compatibilidade com deploy na Vercel.
    

Avalie alternativas como Supabase, Payload CMS, Directus ou uma solução própria. Compare custos, escalabilidade, complexidade, segurança e facilidade de manutenção.

Apresente uma recomendação técnica fundamentada. Não escolha uma tecnologia apenas por familiaridade.

## 3. Painel administrativo: gerenciamento de produtos

Crie o planejamento de uma interface administrativa completa, com cadastro manual de produtos.

Todos os campos necessários deverão ser considerados, incluindo:

**Identificação e informações gerais**

- Nome do produto.
    
- SKU / código interno.
    
- Código de barras (EAN/GTIN).
    
- Descrição curta.
    
- Descrição completa.
    
- Marca e fabricante.
    
- Modelo.
    
- Categoria principal.
    
- Subcategorias.
    
- Tags e palavras-chave.
    
- Status: rascunho, publicado, arquivado.
    
- Produto em destaque.
    
- Produto novo ou lançamento.
    

**Preços e condições comerciais**

- Preço de venda.
    
- Preço promocional.
    
- Preço de custo (restrito ao administrador).
    
- Moeda.
    
- Condições de parcelamento, quando aplicável.
    
- Datas de início e término da promoção.
    

**Estoque e logística**

- Quantidade disponível.
    
- Controle de estoque ativado/desativado.
    
- Estoque mínimo.
    
- Disponibilidade.
    
- Peso.
    
- Altura.
    
- Largura.
    
- Comprimento.
    
- Informações de envio.
    
- Prazo de preparação e despacho.
    

**Imagens e arquivos**

- Upload de múltiplas imagens.
    
- Imagem principal.
    
- Galeria.
    
- Ordenação das imagens.
    
- Texto alternativo (ALT).
    
- Legendas.
    
- Upload de manuais, fichas técnicas e documentos PDF.
    
- Vídeos ou links externos, quando aplicável.
    

**Características técnicas**

- Especificações técnicas personalizáveis.
    
- Tabelas de características.
    
- Potência, tensão, temperatura de cor, fluxo luminoso, dimensões, materiais e demais atributos pertinentes aos produtos de iluminação.
    
- Variações de produtos, como potência, tamanho, acabamento, cor e voltagem.
    
- SKU e estoque individual por variação.
    

Os atributos técnicos devem ser flexíveis, permitindo adicionar novos campos sem precisar modificar o código do sistema.

## 4. Gerenciamento de categorias

O painel deverá permitir:

- Criar, editar e excluir categorias.
    
- Criar hierarquia de categorias e subcategorias.
    
- Definir nome, descrição e imagem.
    
- Definir slug personalizado.
    
- Definir ordem de exibição.
    
- Associar produtos a múltiplas categorias, se necessário.
    
- Configurar SEO individual para cada categoria.
    
- Controlar publicação e visibilidade.
    

A exclusão de categorias deverá considerar os produtos vinculados, evitando perda ou inconsistência de dados.

## 5. Importação e exportação de produtos

Desenvolva o planejamento de um módulo de importação em massa.

O administrador deverá conseguir:

- Fazer upload de arquivos CSV.
    
- Fazer upload de arquivos XLS e XLSX.
    
- Baixar um modelo de planilha padronizado.
    
- Importar centenas ou milhares de produtos.
    
- Mapear colunas da planilha para os campos do banco de dados.
    
- Visualizar uma prévia antes de confirmar a importação.
    
- Validar campos obrigatórios.
    
- Identificar produtos duplicados por SKU.
    
- Identificar categorias inexistentes.
    
- Apresentar erros por linha e coluna.
    
- Corrigir inconsistências antes de concluir.
    
- Escolher entre criar novos produtos ou atualizar produtos existentes.
    
- Importar categorias e atributos.
    
- Importar URLs de imagens ou associar imagens posteriormente.
    
- Gerar relatório de sucesso e falhas.
    

A importação deverá ser transacional quando possível, com tratamento de erros, logs e possibilidade de reprocessamento seguro.

Também deverá existir exportação do catálogo para CSV/XLSX, respeitando permissões administrativas.

## 6. SEO completo para produtos e categorias

Cada produto e categoria deverá possuir configurações individuais de SEO.

**SEO On-page:**

- Meta title.
    
- Meta description.
    
- URL amigável (slug).
    
- Palavra-chave principal.
    
- Palavras-chave secundárias.
    
- URL canonical.
    
- Meta robots (index/noindex e follow/nofollow).
    
- Open Graph title.
    
- Open Graph description.
    
- Open Graph image.
    
- Twitter/X Card.
    
- ALT de todas as imagens.
    

**SEO técnico:**

- Schema.org Product.
    
- Offer e AggregateRating, somente quando houver dados reais.
    
- BreadcrumbList.
    
- Organization.
    
- WebSite.
    
- Sitemap XML dinâmico.
    
- Robots.txt.
    
- Canonicalização de URLs.
    
- Redirecionamentos 301 para produtos e categorias que tiverem seus slugs alterados.
    
- Tratamento de páginas removidas e erros 404.
    
- URLs indexáveis e controle de indexação.
    

Considere também a performance, Core Web Vitals, renderização SSR/SSG e estratégias de atualização das páginas após alterações no catálogo.

## 7. Funcionalidades adicionais do painel

Planeje também:

- Dashboard com indicadores de produtos cadastrados, publicados, rascunhos e estoque baixo.
    
- Busca de produtos por nome, SKU e categoria.
    
- Filtros avançados.
    
- Edição em massa.
    
- Duplicação de produtos.
    
- Exclusão lógica e recuperação de registros.
    
- Histórico de alterações.
    
- Gerenciamento de usuários administrativos e permissões.
    
- Registro de atividades (logs).
    
- Pré-visualização de produtos antes da publicação.
    
- Gerenciamento de banners e conteúdos comerciais, se compatível com a arquitetura.
    

## 8. Integração com o e-commerce público

O site atual deverá continuar utilizando sua identidade visual, componentes, tipografia, cores, layouts e experiência de navegação.

O novo sistema deverá permitir que:

- Produtos cadastrados no painel apareçam automaticamente na loja.
    
- Categorias sejam atualizadas automaticamente.
    
- Alterações de preços e descrições sejam refletidas no site.
    
- Produtos despublicados deixem de aparecer nas páginas públicas.
    
- Filtros e mecanismos de busca utilizem dados reais do banco.
    
- Páginas individuais de produtos sejam geradas dinamicamente.
    
- Páginas de categorias sejam atualizadas sem intervenção no código.
    

Não introduza mudanças visuais desnecessárias no e-commerce atual.

## 9. Segurança, integridade e escalabilidade

Considere obrigatoriamente:

- Autenticação segura.
    
- Controle de permissões por perfil.
    
- Proteção de rotas administrativas.
    
- Validação de dados no frontend e backend.
    
- Proteção contra uploads maliciosos.
    
- Limites de tamanho e tipos de arquivos permitidos.
    
- Proteção de credenciais e variáveis de ambiente.
    
- Políticas de acesso ao banco de dados.
    
- Backup e recuperação.
    
- Logs de auditoria.
    
- Integridade referencial.
    
- Prevenção de duplicidade de produtos.
    
- Paginação e consultas otimizadas.
    
- Estratégia para crescimento do catálogo.
    

Não exponha chaves privadas, credenciais administrativas ou operações privilegiadas no frontend.

## 10. Planejamento de implementação

Após a auditoria, apresente um plano dividido em etapas:

1. Diagnóstico técnico do projeto atual.
    
2. Definição da arquitetura e tecnologias.
    
3. Modelagem do banco de dados.
    
4. Desenvolvimento da autenticação e painel administrativo.
    
5. Implementação do cadastro de produtos.
    
6. Implementação de categorias e atributos dinâmicos.
    
7. Importação e exportação CSV/XLSX.
    
8. Implementação do SEO.
    
9. Integração com o frontend Astro.
    
10. Testes, segurança e validação.
    
11. Deploy e documentação.
    

Para cada etapa, informe:

- Objetivo.
    
- Arquivos e módulos envolvidos.
    
- Alterações necessárias.
    
- Dependências técnicas.
    
- Riscos.
    
- Critérios de aceitação.
    
- Testes necessários.
    

## 11. Entregáveis obrigatórios

Ao finalizar a análise, apresente:

1. Diagnóstico da arquitetura atual.
    
2. Arquitetura proposta com diagrama de funcionamento.
    
3. Comparativo das tecnologias avaliadas.
    
4. Modelagem completa do banco de dados.
    
5. Estrutura sugerida de diretórios e módulos.
    
6. Lista completa dos campos de produtos e categorias.
    
7. Fluxo de importação CSV/XLSX.
    
8. Wireframe ou descrição das telas do painel administrativo.
    
9. Estratégia de SEO.
    
10. Plano de segurança.
    
11. Roadmap de implementação priorizado.
    
12. Estimativa de complexidade e dependências.
    

## DIRETRIZES IMPORTANTES

- Não comece a programar antes de concluir o diagnóstico e apresentar a arquitetura proposta.
    
- Não invente tecnologias, integrações ou funcionalidades já existentes no projeto.
    
- Não altere arbitrariamente a identidade visual do QLS.
    
- Não crie uma solução improvisada baseada apenas em arquivos JSON ou planilhas como banco de dados.
    
- Não deixe o gerenciamento de produtos dependente de alterações manuais no código.
    
- Priorize uma solução profissional, segura, escalável e de fácil manutenção.
    
- Considere que o catálogo poderá crescer para milhares de produtos.
    
- Evite complexidade desnecessária, mas não comprometa a arquitetura para economizar algumas etapas iniciais.
    

**Resultado esperado:** transformar o QLS em um e-commerce com gestão profissional de catálogo, permitindo que um usuário sem conhecimento de programação cadastre produtos individualmente, importe grandes catálogos por planilhas, gerencie categorias, imagens, estoque, atributos técnicos e SEO por meio de um painel administrativo próprio, mantendo o Astro como frontend da loja.
