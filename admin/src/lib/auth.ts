import { jwtVerify } from 'jose';
import { cookies } from 'next/headers';

export const ADMIN_COOKIE_NAME = 'ksr_admin_session';

export type AdminRole = 'admin' | 'manager' | 'viewer';

export interface AdminSessionPayload {
  email: string;
  role: AdminRole;
  iat?: number;
  exp?: number;
}

function getJwtSecret(): Uint8Array {
  const secret = process.env.JWT_SECRET?.trim();
  if (!secret) {
    if (process.env.NODE_ENV === 'production') {
      throw new Error('JWT_SECRET environment variable must be set in production.');
    }
    return new TextEncoder().encode('ksr-coconuts-local-dev-only-secret');
  }
  return new TextEncoder().encode(secret);
}

const VALID_ROLES = new Set<AdminRole>(['admin', 'manager', 'viewer']);

export async function verifyAdminToken(token: string): Promise<AdminSessionPayload | null> {
  try {
    const { payload } = await jwtVerify(token, getJwtSecret());
    if (
      typeof payload.email !== 'string' ||
      typeof payload.role !== 'string' ||
      !VALID_ROLES.has(payload.role as AdminRole)
    ) {
      return null;
    }
    return {
      email: payload.email,
      role: payload.role as AdminRole,
      iat: payload.iat,
      exp: payload.exp,
    };
  } catch {
    return null;
  }
}

export async function getAdminSession(): Promise<AdminSessionPayload | null> {
  const cookieStore = await cookies();
  const token = cookieStore.get(ADMIN_COOKIE_NAME)?.value;
  if (!token) return null;
  return verifyAdminToken(token);
}
