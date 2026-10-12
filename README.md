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

## Structure
- Pages: `src/pages/` (index, produtos, sobre, contato). Products live in `src/data/products.js`.
- Images in `public/img` (taken from the brand presentation; replace with final photography).
- Technical figures (CRI 95+, 2700–6500K, 0–100%, 12 mm) are placeholders: confirm against real spec sheets.
