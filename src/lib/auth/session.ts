import crypto from 'node:crypto';
import type { AstroCookies } from 'astro';
import type { StaffUser, UserRole } from '../../types/catalog';
import { loadDb, recordAudit, saveDb } from '../db/store';
import { getSupabasePublicClient, isSupabaseConfigured } from '../db/supabase';

export const SESSION_COOKIE_NAME = 'qls_admin_session';

function getSecret(): string {
  return (
    import.meta.env?.ADMIN_SESSION_SECRET ||
    process.env.ADMIN_SESSION_SECRET ||
    'qls-super-secret-session-key-change-in-production-2026'
  );
}

export interface SessionPayload {
  sub: string;
  email: string;
  name: string;
  role: UserRole;
  exp: number;
}

export function signSessionToken(payload: Omit<SessionPayload, 'exp'>, ttlSeconds = 60 * 60 * 12): string {
  const fullPayload: SessionPayload = {
    ...payload,
    exp: Math.floor(Date.now() / 1000) + ttlSeconds,
  };
  const data = Buffer.from(JSON.stringify(fullPayload), 'utf8').toString('base64url');
  const sig = crypto.createHmac('sha256', getSecret()).update(data).digest('base64url');
  return `${data}.${sig}`;
}

export function verifySessionToken(token?: string | null): SessionPayload | null {
  if (!token || !token.includes('.')) return null;
  const [data, sig] = token.split('.');
  if (!data || !sig) return null;
  const expectedSig = crypto.createHmac('sha256', getSecret()).update(data).digest('base64url');
  if (sig.length !== expectedSig.length) return null;
  if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expectedSig))) return null;

  try {
    const parsed = JSON.parse(Buffer.from(data, 'base64url').toString('utf8')) as SessionPayload;
    if (parsed.exp < Math.floor(Date.now() / 1000)) return null;
    return parsed;
  } catch {
    return null;
  }
}

export function getSessionFromCookies(cookies: AstroCookies): SessionPayload | null {
  const raw = cookies.get(SESSION_COOKIE_NAME)?.value;
  return verifySessionToken(raw);
}

export function setSessionCookie(cookies: AstroCookies, token: string): void {
  cookies.set(SESSION_COOKIE_NAME, token, {
    path: '/',
    httpOnly: true,
    sameSite: 'lax',
    secure: import.meta.env?.PROD ?? false,
    maxAge: 60 * 60 * 12,
  });
}

export function clearSessionCookie(cookies: AstroCookies): void {
  cookies.delete(SESSION_COOKIE_NAME, { path: '/' });
}

export async function authenticateStaff(
  emailInput: string,
  passwordInput: string
): Promise<{ user: StaffUser; token: string } | { error: string }> {
  const email = (emailInput || '').trim().toLowerCase();
  const password = passwordInput || '';

  if (!email || !password) {
    return { error: 'Informe o e-mail e a senha.' };
  }

  // 1. If Supabase is configured, try Supabase Auth first
  if (isSupabaseConfigured()) {
    const supa = getSupabasePublicClient();
    if (supa) {
      const { data, error } = await supa.auth.signInWithPassword({ email, password });
      if (!error && data.user) {
        const db = loadDb();
        const localProfile = db.users.find((u) => u.email.toLowerCase() === email);
        const role: UserRole = localProfile?.role || 'admin';
        const user: StaffUser = localProfile || {
          id: data.user.id,
          email,
          full_name: data.user.user_metadata?.full_name || email,
          role,
          is_active: true,
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
        };
        const token = signSessionToken({
          sub: user.id,
          email: user.email,
          name: user.full_name,
          role: user.role,
        });
        recordAudit({
          actor_id: user.id,
          actor_email: user.email,
          action: 'AUTH_LOGIN',
          entity_type: 'auth',
          entity_id: user.id,
          summary: `Login administrativo via Supabase Auth (${user.role}).`,
        });
        return { user, token };
      }
    }
  }

  // 2. Local staff authentication
  const db = loadDb();
  const user = db.users.find((u) => u.email.toLowerCase() === email);
  if (!user || !user.is_active) {
    return { error: 'Credenciais inválidas ou usuário inativo.' };
  }

  const adminPass = import.meta.env?.ADMIN_DEFAULT_PASSWORD || process.env.ADMIN_DEFAULT_PASSWORD || 'QLS@Admin2026!';
  const editorPass = import.meta.env?.EDITOR_DEFAULT_PASSWORD || process.env.EDITOR_DEFAULT_PASSWORD || 'QLS@Editor2026!';
  const viewerPass = 'QLS@Viewer2026!';

  const expectedPass =
    user.password_hash ||
    (user.role === 'admin' ? adminPass : user.role === 'editor' ? editorPass : viewerPass);

  if (password !== expectedPass) {
    return { error: 'E-mail ou senha incorretos.' };
  }

  const token = signSessionToken({
    sub: user.id,
    email: user.email,
    name: user.full_name,
    role: user.role,
  });

  recordAudit({
    actor_id: user.id,
    actor_email: user.email,
    action: 'AUTH_LOGIN',
    entity_type: 'auth',
    entity_id: user.id,
    summary: `Login realizado no painel (${user.role}).`,
  });

  return { user, token };
}

export function upsertStaffUser(
  input: {
    id?: string;
    email: string;
    full_name: string;
    role: UserRole;
    is_active?: boolean;
    password?: string;
  },
  actorEmail = 'admin@qls.com.au'
): StaffUser {
  const db = loadDb();
  const now = new Date().toISOString();
  const email = input.email.trim().toLowerCase();

  if (input.id) {
    const idx = db.users.findIndex((u) => u.id === input.id);
    if (idx === -1) throw new Error('Usuário não encontrado.');
    const existing = db.users[idx];
    const updated: StaffUser = {
      ...existing,
      email,
      full_name: input.full_name.trim(),
      role: input.role,
      is_active: input.is_active ?? existing.is_active,
      password_hash: input.password ? input.password : existing.password_hash,
      updated_at: now,
    };
    db.users[idx] = updated;
    saveDb(db);
    recordAudit({
      actor_email: actorEmail,
      action: 'USER_UPDATE',
      entity_type: 'user',
      entity_id: updated.id,
      summary: `Usuário "${updated.full_name}" (${updated.email}) atualizado para perfil ${updated.role}.`,
    });
    return updated;
  } else {
    if (db.users.some((u) => u.email.toLowerCase() === email)) {
      throw new Error(`Já existe um usuário com o e-mail "${email}".`);
    }
    const created: StaffUser = {
      id: `user-${Date.now()}`,
      email,
      full_name: input.full_name.trim(),
      role: input.role,
      is_active: input.is_active ?? true,
      password_hash: input.password || 'QLS@Staff2026!',
      created_at: now,
      updated_at: now,
    };
    db.users.push(created);
    saveDb(db);
    recordAudit({
      actor_email: actorEmail,
      action: 'USER_CREATE',
      entity_type: 'user',
      entity_id: created.id,
      summary: `Novo usuário administrativo "${created.full_name}" (${created.email}, ${created.role}) cadastrado.`,
    });
    return created;
  }
}
