import { defineMiddleware } from 'astro:middleware';
import { getSessionFromCookies } from './lib/auth/session';
import { loadDb } from './lib/db/store';

export const onRequest = defineMiddleware(async (context, next) => {
  const { url, cookies, redirect } = context;
  const pathname = url.pathname;

  // 1. Check 301/302/410 redirects table for public pages
  if (!pathname.startsWith('/admin') && !pathname.startsWith('/api') && !pathname.startsWith('/_')) {
    try {
      const db = loadDb();
      const cleanPath = pathname.length > 1 && pathname.endsWith('/') ? pathname.slice(0, -1) : pathname;
      const rule = db.redirects.find((r) => r.is_active && r.from_path === cleanPath);
      if (rule) {
        if (rule.status_code === 410) {
          return new Response('410 Gone — This product or category has been permanently removed.', {
            status: 410,
            headers: { 'Content-Type': 'text/plain; charset=utf-8', 'X-Robots-Tag': 'noindex' },
          });
        }
        return redirect(rule.to_path || '/products', rule.status_code as 301 | 302 | 307 | 308);
      }
    } catch {
      // Ignore redirect check errors
    }
  }

  // 2. Protect /admin and /api/admin routes
  const isAdminPage = pathname.startsWith('/admin');
  const isAdminApi = pathname.startsWith('/api/admin');
  const isLoginPage = pathname === '/admin/login' || pathname === '/api/admin/auth';

  const session = getSessionFromCookies(cookies);
  (context.locals as any).user = session;

  if ((isAdminPage || isAdminApi) && !isLoginPage) {
    if (!session) {
      if (isAdminApi) {
        return new Response(JSON.stringify({ error: 'Não autenticado. Faça login no painel.' }), {
          status: 401,
          headers: { 'Content-Type': 'application/json' },
        });
      }
      return redirect(`/admin/login?next=${encodeURIComponent(pathname)}`);
    }

    // Admin-only routes
    const adminOnlyPaths = ['/admin/users', '/admin/settings', '/admin/activity'];
    if (adminOnlyPaths.some((p) => pathname.startsWith(p)) && session.role !== 'admin') {
      return redirect('/admin?denied=1');
    }
  }

  const response = await next();

  // 3. Security headers on admin responses
  if (isAdminPage || isAdminApi) {
    response.headers.set('X-Robots-Tag', 'noindex, nofollow');
    response.headers.set('X-Frame-Options', 'DENY');
    response.headers.set('X-Content-Type-Options', 'nosniff');
    response.headers.set('Cache-Control', 'no-store, must-revalidate');
  }

  return response;
});
