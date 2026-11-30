import fs from 'node:fs';
import path from 'node:path';
import type { APIRoute } from 'astro';
import { getSessionFromCookies } from '../../../lib/auth/session';
import { slugify } from '../../../lib/validation/schemas';
import { recordAudit } from '../../../lib/db/store';

const MAX_IMAGE_BYTES = 10 * 1024 * 1024; // 10 MB
const MAX_PDF_BYTES = 20 * 1024 * 1024; // 20 MB

export function detectFileSignature(buf: Buffer): { mime: string; ext: string } | null {
  if (buf.length < 12) return null;

  // JPEG: FF D8 FF
  if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) {
    return { mime: 'image/jpeg', ext: 'jpg' };
  }
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47) {
    return { mime: 'image/png', ext: 'png' };
  }
  // WebP: RIFF .... WEBP
  if (
    buf.subarray(0, 4).toString('ascii') === 'RIFF' &&
    buf.subarray(8, 12).toString('ascii') === 'WEBP'
  ) {
    return { mime: 'image/webp', ext: 'webp' };
  }
  // AVIF: .... ftypavif or ftypmif1
  if (
    buf.subarray(4, 8).toString('ascii') === 'ftyp' &&
    ['avif', 'avis', 'mif1'].includes(buf.subarray(8, 12).toString('ascii'))
  ) {
    return { mime: 'image/avif', ext: 'avif' };
  }
  // PDF: %PDF-
  if (buf.subarray(0, 5).toString('ascii') === '%PDF-') {
    return { mime: 'application/pdf', ext: 'pdf' };
  }

  return null;
}

export const POST: APIRoute = async ({ request, cookies }) => {
  const session = getSessionFromCookies(cookies);
  if (!session || session.role === 'viewer') {
    return new Response(JSON.stringify({ error: 'Permissão negada para upload.' }), {
      status: 403,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const formData = await request.formData();
    const file = formData.get('file');
    const seoPrefix = slugify(String(formData.get('seo_prefix') || 'qls-product'));

    if (!file || !(file instanceof File)) {
      return new Response(JSON.stringify({ error: 'Nenhum arquivo enviado.' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const arrayBuf = await file.arrayBuffer();
    const buf = Buffer.from(arrayBuf);
    const sig = detectFileSignature(buf);

    if (!sig) {
      return new Response(
        JSON.stringify({
          error: 'Formato de arquivo não permitido ou assinatura inválida. Use apenas JPG, PNG, WebP, AVIF ou PDF.',
        }),
        { status: 400, headers: { 'Content-Type': 'application/json' } }
      );
    }

    const maxAllowed = sig.mime === 'application/pdf' ? MAX_PDF_BYTES : MAX_IMAGE_BYTES;
    if (buf.length > maxAllowed) {
      return new Response(
        JSON.stringify({
          error: `Arquivo excede o tamanho máximo permitido (${Math.round(maxAllowed / 1024 / 1024)} MB).`,
        }),
        { status: 400, headers: { 'Content-Type': 'application/json' } }
      );
    }

    const baseName = slugify(file.name.replace(/\.[^.]+$/, '')) || 'media';
    const fileName = `${seoPrefix}-${baseName}-${Date.now().toString().slice(-5)}.${sig.ext}`;
    const subFolder = sig.mime === 'application/pdf' ? 'docs' : 'products';
    const outDir = path.resolve(process.cwd(), 'public', 'uploads', subFolder);

    if (!fs.existsSync(outDir)) {
      fs.mkdirSync(outDir, { recursive: true });
    }

    const outPath = path.join(outDir, fileName);
    fs.writeFileSync(outPath, buf);

    const publicUrl = `/uploads/${subFolder}/${fileName}`;

    recordAudit({
      actor_email: session.email,
      action: 'MEDIA_UPLOAD',
      entity_type: 'media',
      summary: `Upload de arquivo: ${publicUrl} (${Math.round(buf.length / 1024)} KB, ${sig.mime})`,
    });

    return new Response(
      JSON.stringify({
        ok: true,
        url: publicUrl,
        fileName,
        mime: sig.mime,
        size_bytes: buf.length,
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
