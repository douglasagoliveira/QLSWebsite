# Guia de Importação e Exportação em Massa (CSV / XLS / XLSX)

O módulo de importação em **`/admin/imports`** permite cadastrar ou atualizar centenas ou milhares de produtos por planilha.

---

## 1. Fluxo Passo a Passo de Importação

1. **Baixar Modelo Oficial:** em `/admin/imports`, clique em **Baixar Modelo XLSX Completo** ou **Baixar Modelo CSV Padrão**.
2. **Upload e Modo:** envie seu arquivo `.csv`, `.xls` ou `.xlsx` e escolha o modo:
   - **Upsert (Recomendado):** cria novos produtos e atualiza existentes pelo `SKU`.
   - **Apenas Criar:** reporta erro caso o `SKU` já exista no banco.
   - **Apenas Atualizar:** atualiza apenas `SKUs` já cadastrados.
3. **Mapeamento e Validação Prévia:**
   - O sistema associa automaticamente as colunas da planilha aos campos do banco (permitindo ajuste manual).
   - Valida campos obrigatórios (`sku`, `name`), tipos numéricos (`price`, `stock_qty`, `cri`), formato de Grau IP (`IP67`), limites de SEO e detecta **SKUs duplicados dentro da própria planilha** informando exatamente a **Linha e a Coluna**.
4. **Correção Inline na Prévia:** você pode corrigir qualquer célula diretamente na tabela de pré-visualização e clicar em **Salvar Correções e Revalidar**.
5. **Confirmação Transacional:** clique em **Confirmar e Importar** para gravar os produtos e gerar o relatório final de criados, atualizados, ignorados e falhas.

---

## 2. Convenções de Formatação nas Colunas

- **Listas / Valores Múltiplos (`highlights`, `tags`, `seo_keywords`):** separar por barra vertical `|` (ex.: `IP67|AC 230 V|Side bend|5-year warranty`).
- **Hierarquia de Categorias (`category_paths`):** usar `>` (ex.: `LED Neon Flex > AC Neon`). Categorias novas podem ser criadas automaticamente na confirmação.
- **Atributos Técnicos Extras (`extra_specs`):** usar `chave=valor` separados por `|` (ex.: `bend_direction=Side Bend|min_bend_diameter=150 mm|max_run_length=30 m`).
