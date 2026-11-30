import type { APIRoute } from 'astro';
import {
  authenticateStaff,
  clearSessionCookie,
  getSessionFromCookies,
  setSessionCookie,
} from '../../../lib/auth/session';
import { recordAudit } from '../../../lib/db/store';

export const POST: APIRoute = async ({ request, cookies, redirect }) => {
  const formData = await request.formData();
  const action = String(formData.get('action') || 'login');

  if (action === 'logout') {
    const session = getSessionFromCookies(cookies);
    if (session) {
      recordAudit({
        actor_id: session.sub,
        actor_email: session.email,
        action: 'AUTH_LOGOUT',
        entity_type: 'auth',
        entity_id: session.sub,
        summary: 'Logout administrativo realizado.',
      });
    }
    clearSessionCookie(cookies);
    return redirect('/admin/login');
  }

  const email = String(formData.get('email') || '');
  const password = String(formData.get('password') || '');
  const nextUrl = String(formData.get('next') || '/admin');

  const result = await authenticateStaff(email, password);
  if ('error' in result) {
    return redirect(`/admin/login?error=${encodeURIComponent(result.error)}&next=${encodeURIComponent(nextUrl)}`);
  }

  setSessionCookie(cookies, result.token);
  return redirect(nextUrl.startsWith('/admin') ? nextUrl : '/admin');
};
