import { NextRequest, NextResponse } from 'next/server';
import bcrypt from 'bcryptjs';
import {
  ADMIN_COOKIE_NAME,
  signAdminToken,
  verifyAdminCredentials,
  type AdminRole,
} from '@/lib/auth';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { AdminUser } from '@/models/AdminUser';
import { LoginHistory } from '@/models/LoginHistory';

function recordLoginAttempt(email: string, success: boolean, ip: string, userAgent: string, reason: string) {
  if (!isMongoConfigured()) return;
  void connectToDatabase()
    .then(() => LoginHistory.create({ email, success, ip, userAgent: userAgent.slice(0, 200), reason }))
    .catch(() => {});
}

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const ua = req.headers.get('user-agent') || '';
  const limit = checkRateLimit(`login:${ip}`, 10, 15 * 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: `Too many login attempts. Try again in ${limit.retryAfterSec}s.` },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const { email, password } = await req.json();
    if (!email || !password) {
      return NextResponse.json(
        { error: 'Email and password are required' },
        { status: 400 }
      );
    }

    const normalizedEmail = String(email).trim().toLowerCase();
    let role: AdminRole = 'admin';
    let valid = await verifyAdminCredentials(normalizedEmail, password);

    if (!valid && isMongoConfigured()) {
      await connectToDatabase();
      const dbUser = await AdminUser.findOne({ email: normalizedEmail, isActive: true });
      if (dbUser && dbUser.passwordHash) {
        valid = await bcrypt.compare(password, dbUser.passwordHash);
        if (valid) {
          role = dbUser.role;
          dbUser.lastLoginAt = new Date();
          void dbUser.save().catch(() => {});
        }
      }
    }

    if (!valid) {
      recordLoginAttempt(normalizedEmail, false, ip, ua, 'Invalid credentials');
      return NextResponse.json(
        { error: 'Invalid email or password' },
        { status: 401 }
      );
    }

    recordLoginAttempt(normalizedEmail, true, ip, ua, `Login successful (${role})`);
    const token = await signAdminToken(normalizedEmail, role);
    const isHttps =
      req.nextUrl.protocol === 'https:' ||
      req.headers.get('x-forwarded-proto') === 'https';

    const response = NextResponse.json({ ok: true, email: normalizedEmail, role });
    response.cookies.set(ADMIN_COOKIE_NAME, token, {
      httpOnly: true,
      sameSite: 'lax',
      secure: isHttps,
      path: '/',
      maxAge: 60 * 60 * 24 * 7, // 7 days
    });

    return response;
  } catch {
    return NextResponse.json({ error: 'Invalid request body' }, { status: 400 });
  }
}
