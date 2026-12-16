import { NextRequest, NextResponse } from 'next/server';
import bcrypt from 'bcryptjs';
import { requireAdminAndDb } from '@/lib/admin-api';
import { recordAuditLog } from '@/lib/site-sync';
import { AdminUser } from '@/models/AdminUser';
import { AuditLog } from '@/models/AuditLog';
import { LoginHistory } from '@/models/LoginHistory';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const [users, auditLogs, loginHistory] = await Promise.all([
      AdminUser.find().select('-passwordHash').sort({ createdAt: -1 }).lean(),
      AuditLog.find().sort({ createdAt: -1 }).limit(60).lean(),
      LoginHistory.find().sort({ createdAt: -1 }).limit(60).lean(),
    ]);

    return NextResponse.json({
      currentUser: auth.session,
      users,
      auditLogs,
      loginHistory,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load security data';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  if (auth.session.role !== 'admin') {
    return NextResponse.json({ error: 'Only primary admin can create users' }, { status: 403 });
  }

  try {
    const body = await req.json();
    const email = String(body.email || '').trim().toLowerCase();
    const name = String(body.name || '').trim();
    const password = String(body.password || '');

    if (!email || !name || password.length < 6) {
      return NextResponse.json(
        { error: 'Name, email, and password (min 6 chars) are required' },
        { status: 400 }
      );
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const created = await AdminUser.create({
      email,
      name,
      role: body.role || 'manager',
      permissions: Array.isArray(body.permissions) ? body.permissions : ['overview', 'orders', 'products'],
      passwordHash,
      isActive: true,
    });

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'create',
      resource: 'security',
      resourceId: String(created._id),
      summary: `Created admin user ${created.email} (${created.role})`,
    });

    return NextResponse.json(
      {
        item: {
          _id: created._id,
          email: created.email,
          name: created.name,
          role: created.role,
          permissions: created.permissions,
          isActive: created.isActive,
        },
      },
      { status: 201 }
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to create admin user';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
