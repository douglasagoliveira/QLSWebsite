# QLS — Quantum Lighting Solutions (Astro site)

    npm install
    cp .env.example .env   # then fill in the values
    npm run dev            # development
    npm run build          # outputs /dist

## Making the quote form deliver requests
Both forms (home and contact) share `src/components/QuoteForm.astro` and post from `src/scripts/main.js`.

1. Create a form at Formspree, Web3Forms, Getform or similar and copy its endpoint URL.
2. Put it in `.env` as `PUBLIC_FORM_ENDPOINT` (and `PUBLIC_FORM_ACCESS_KEY` for Web3Forms).
3. Set `PUBLIC_CONTACT_EMAIL` and `PUBLIC_CONTACT_PHONE`, which are also shown on the Contact page.

With no endpoint set, submitting opens the visitor's email app with the request pre-filled, addressed to `PUBLIC_CONTACT_EMAIL`.
Each submission includes name, email, phone, project details, the products added to the quote list and the page it was sent from. A hidden honeypot field filters basic spam bots.

## Structure & Navigation
- **Pages** in `src/pages/`:
  - `/` (`index.astro`): Home with brand manifesto, scrollytelling, collection preview, 3-step process, performance metrics, and quote form.
  - `/produtos` (`produtos.astro`): Full 12-product collection with dual-image ambient + studio carousels, category filtering, search, and quote drawer.
  - `/sobre` (`sobre.astro`): Brand story, symbol geometry, and 8 architectural principles.
  - `/contato` (`contato.astro`): Direct contact details and quote form.
- **Sitemap & SEO**:
  - `public/sitemap.xml`: Canonical XML sitemap indexing all 4 live routes.
  - `public/robots.txt`: Search crawler directives pointing to `https://qls.com.au/sitemap.xml`.
- **Products**: `src/data/products.js` (12 products mapped with technical specs and LEDYi product photography).
- **Images**: `public/img` and `public/img/products/`.
- **Design System**: Comprehensive tokens, layout, and component rules documented in `DESIGN.md`.

