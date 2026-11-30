import type { APIRoute } from 'astro';
import { getProductBySku, loadDb, recordAudit, saveDb } from '../../lib/db/store';

export const POST: APIRoute = async ({ request }) => {
  try {
    const body = await request.json();

    // Honeypot spam filter
    if (body.website) {
      return new Response(JSON.stringify({ ok: true, reference: 'QLS-OK' }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const name = String(body.name || '').trim();
    const email = String(body.email || '').trim();
    if (!name || !email || !email.includes('@')) {
      return new Response(JSON.stringify({ error: 'Please provide a valid name and email address.' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const db = loadDb();
    const nextId = db.quotes.reduce((max, q) => Math.max(max, q.id), 0) + 1;
    const now = new Date().toISOString();
    const datePart = now.slice(2, 10).replace(/-/g, '');
    const randPart = Math.random().toString(36).substring(2, 7).toUpperCase();
    const reference = `QLS-${datePart}-${randPart}`;

    const rawItems: { id: string; name: string }[] = Array.isArray(body.items) ? body.items : [];
    const items = rawItems.map((it, idx) => {
      const prod = getProductBySku(it.id, 'public');
      return {
        id: idx + 1,
        quote_id: nextId,
        product_id: prod?.id || null,
        variant_id: null,
        sku_snapshot: String(it.id || 'CUSTOM'),
        name_snapshot: String(it.name || prod?.name || 'Custom Item'),
        quantity: 1,
        room: null,
        notes: null,
      };
    });

    const projectTypeRaw = String(body.project_type || 'home').toLowerCase();
    const projectType = projectTypeRaw.includes('penthouse')
      ? 'penthouse'
      : projectTypeRaw.includes('store')
        ? 'store'
        : projectTypeRaw.includes('retailer')
          ? 'retailer'
          : 'home';

    const newQuote = {
      id: nextId,
      reference,
      name,
      email,
      phone: String(body.phone || '').trim() || null,
      profile: String(body.profile || '').trim() || null,
      project_type: projectType,
      timeframe: String(body.timeframe || '').trim() || null,
      message: String(body.message || '').trim() || null,
      status: 'new' as const,
      source: String(body.page || '/'),
      internal_notes: null,
      items,
      created_at: now,
      updated_at: now,
    };

    db.quotes.unshift(newQuote);
    saveDb(db);

    recordAudit({
      actor_email: email,
      action: 'QUOTE_SUBMITTED',
      entity_type: 'quote',
      entity_id: nextId,
      summary: `Novo orçamento ${reference} enviado por ${name} (${items.length} produto(s)).`,
    });

    return new Response(
      JSON.stringify({
        ok: true,
        reference,
        quote_id: nextId,
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    );
  } catch (e) {
    return new Response(JSON.stringify({ error: (e as Error).message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
