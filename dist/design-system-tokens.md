# QLS Design System — Documentação de Tokens

## Marca: Quantum Lighting Solutions (QLS)
Base: APRESENTAÇÃO QLS.pdf (9 páginas) — marca de iluminação de luxo
Referência visual: goDaylight.com (creme, serifas elegantes, transições suaves)

## Tokens de Cor
| Token | Hex | Uso |
|---|---|---|
| `--qls-ink` | #0a0a0a | Texto principal, fundos de botões |
| `--qls-paper` | #f4f1ea | Fundo principal (quente, inspirado no goDaylight) |
| `--qls-paper-deep` | #ece8d8 | Superfícies de cards |
| `--qls-cream` | #faf8f3 | Seções claras |
| `--qls-gold` | #c9a84c | Acento dourado — destaque, hover, linhas |
| `--qls-gold-deep` | #a8843a | Gold profundo (hover, ativo) |
| `--qls-brown` | #3d2b1f | Texto escuro em fundos claros |
| `--qls-brown-soft` | #6b5245 | Texto secundário |
| `--qls-line` | rgba(61,43,31,0.10) | Bordas sutis |

## Tokens de Tipografia
- `font-display`: Cormorant Garamond (serif elegante) — títulos, h1, h2, logo
- `font-body`: Instrument Sans (geométrica) — corpo, botões, labels
- Escala fluida: `clamp(2rem, 4vw, 3.4rem)` para h2

## Componentes Criados
1. `.nav-bar` — navegação fixa com blur
2. `.hero` — apresentação da marca com imagem de fundo
3. `.features-grid` — scrollytelling com imagens fixas
4. `.card` — card de produto com tag, specs e botão
5. `.symbol-grid` — identidade visual (4 pilares da marca)
6. `.steps-sec` — processo de compra com visual de celular
7. `.quote-form` — formulário de orçamento
8. `.site-footer` — rodapé multi-coluna

## Princípios Visuais (do PDF)
- Símbolo: ponto de luz estilizado + quadrado (espaços)
- Frase-chave: "A QLS não vende LED, vende a experiência de um espaço transformado"
- Produtos: Tunable, Atmosphere, Waterproof, Seamless, Dotless, Bespoke, Precision, Dimmable
- Aplicações: Residências, coberturas, lojas de alto padrão

## Estilo goDaylight Adotado
- Fundo creme (#f4f1ea) em vez de preto puro
- Serifas elegantes para títulos
- Botões com borda sutil e bordas arredondadas (pill shape)
- Transições suaves (ease cubic-bezier)
- Layout generoso, sem aglomeração
- Imagens de alta qualidade como base visual

## Arquivo Gerado
- `public/design-system.html` (38.657 chars)
- Inclui HTML completo, CSS inline, JavaScript interativo, todos os componentes
